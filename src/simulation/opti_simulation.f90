! Copyright 2025, BRGM
! 
! This file is part of Rameau.
! 
! Rameau is free software: you can redistribute it and/or modify it under the
! terms of the GNU General Public License as published by the Free Software
! Foundation, either version 3 of the License, or (at your option) any later
! version.
! 
! Rameau is distributed in the hope that it will be useful, but WITHOUT ANY
! WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A
! PARTICULAR PURPOSE. See the GNU General Public License for more details.
! 
! You should have received a copy of the GNU General Public License along with
! Rameau. If not, see <https://www.gnu.org/licenses/>.
!
module mod_opti_simulation
    use mod_simulation
    use mod_ridge_regression
    use mod_optimization_settings
    use mod_states
    use mod_my_date
    use tomlf_error, only : toml_error, make_error
    use stdlib_sorting, only : sort_index, int_index

    use mod_pumping_reservoir

    implicit none

    integer, parameter, private :: ntotal_param = 23 ! Total number of physical parameters (except GW)
    integer, parameter, private :: ntotal_gw = 5 ! Number of parameters for GW
    integer, parameter, private :: ntotal_infl = 2 ! Number of parameters for influences
    integer, parameter, private :: ntotal_reg = 6 ! Number of regression parameters

    real, private :: f1_prec

    abstract interface
        function objective_function(obs, sim, abs) result(value)
            real, intent(in) :: obs(:, :)
            real, intent(in) :: sim(:, :)
            real, intent(in) :: abs
            real, allocatable :: value(:)
        end function
    end interface

    type :: mask_index
        integer, allocatable :: riv(:)
        integer, allocatable :: gw(:)
    end type

    type :: opti_param
        type(parameter) :: par
        integer :: id_watershed
        integer :: id_local_par
        logical :: opti_save
    end type

    type, extends(simulation) :: opti_simulation
        type(optimization_settings) :: opt
        integer, private :: iopti_start
        integer, private :: iopti_end
        type(input) :: riverobs
        type(opti_param), private, allocatable :: param(:)
        logical, private, allocatable :: mask_watershed(:)
        logical, private, allocatable :: reg_opti_save(:)
        type(mask_index), private :: mask_index_watershed
        integer, private :: n
        integer(int_index), private, allocatable :: id_sort(:)
    contains
        procedure :: init_opti
        procedure, private :: init_param
        procedure, private :: get_inc_par
        procedure, private :: set_inc_par
        procedure, private :: get_param
        procedure, private :: set_param
        procedure, private :: get_param_opti
        procedure, private :: set_param_opti
        procedure, private :: set_param_opti_and_bounds
        procedure, private :: set_param_sameas_values
        procedure, private :: set_mask_index_watershed
        procedure, private :: update_mask
        procedure, private :: foptim
        procedure, private :: get_objective
        procedure, private :: threshold_effect
        procedure, private :: update_opti
        procedure :: set_opti_metrics
        procedure :: optimize
        procedure, private :: check_groundwater_sameas
        procedure, private :: check_influences_sameas
        procedure, private :: check_opti_obs
        procedure, private :: return_iopti
        procedure, private :: correlation_riverflow
        procedure, private :: correlation_watertable
        procedure, private :: finalize
        procedure, private :: rosace_argum_tol_opt
        procedure :: write_opti_simulation_outputs
    end type

contains

    subroutine init_opti( &
        self, &
        opt, &
        sim_opts, &
        inputc, &
        init_states, &
        watershed_tree, &
        output_opts, &
        error &
    )
        class(opti_simulation), intent(inout) :: self
        type(optimization_settings), intent(in) :: opt
        type(input_collection), intent(in) :: inputc
        type(states_collection), intent(in) :: init_states
        type(simulation_settings), intent(in) :: sim_opts
        type(tree), intent(in) :: watershed_tree
        type(output_settings), intent(in) :: output_opts
        type(toml_error), allocatable, intent(out) :: error

        integer :: i, j
        real, allocatable :: tmp(:)
        integer, allocatable :: id_watersheds(:)

        self%opt = opt

        call self%init_simulation( &
            sim_opts, inputc, init_states, watershed_tree, output_opts, error &
        )
        if (allocated(error)) return

        associate(watersheds => self%watershed_tree%watersheds)

        ! Define iopti indices
        call self%return_iopti( &
            self%opt%starting_date%date_sec, self%iopti_start &
        )
        if (self%iopti_start < 0) then
            self%iopti_start = self%sim_opts%istarting_date
        else if (self%iopti_start < self%sim_opts%istarting_date) then
            call make_error(error, &
                'Optimization starting date older than simulation starting date' &
            )
            return
        else if (self%iopti_start == 0) then
            call make_error(error, &
                'Optimization starting date not included in time steps.' &
            )
            return
        endif

        call self%return_iopti( &
            self%opt%ending_date%date_sec, self%iopti_end &
        )
        if (self%iopti_end < 0) then
            self%iopti_end = self%ntimestep
        else if (self%iopti_end < self%iopti_start) then
            call make_error(error, &
                'Optimization ending date older than optimization starting date' &
            )
            return
        else if (self%iopti_end == 0) then
            call make_error(error, &
                'Optimization ending date not included in time steps.' &
            )
            return
        endif

        ! Reinit optimization starting and ending date
        call self%opt%starting_date%init( &
            self%inputc%rainfall%dates(self%iopti_start)%date &
        )

        call self%opt%ending_date%init( &
            self%inputc%rainfall%dates(self%iopti_end)%date &
        )

        ! Check consitence of sameas option for groundwater reservoirs
        do i = 1, self%watershed_tree%nwatershed
            if (.not. watersheds(i)%is_confluence) then
                do j = 1, size(watersheds(i)%gw%res)
                    call self%check_groundwater_sameas( &
                        watersheds(i)%gw%res(j)%exchanges, j, error)
                    if (allocated(error)) return
                    call self%check_groundwater_sameas( &
                        watersheds(i)%gw%res(j)%halflife%tdrain, j, error)
                    if (allocated(error)) return
                    call self%check_groundwater_sameas( &
                        watersheds(i)%gw%res(j)%halflife%tbaseflow, j, error)
                    if (allocated(error)) return
                    call self%check_groundwater_sameas( &
                        watersheds(i)%gw%res(j)%overflow%halflife%time, j, error)
                    if (allocated(error)) return
                    call self%check_groundwater_sameas( &
                        watersheds(i)%gw%res(j)%overflow%threshold, j, error)
                    if (allocated(error)) return
                enddo
                if (allocated(watersheds(i)%influences%gwi)) then
                    do j = 1, size(watersheds(i)%influences%gwi)
                        call self%check_influences_sameas( &
                            watersheds(i)%influences%gwi(j)%halflife_fall%time, &
                            j, error)
                        if (allocated(error)) return
                        call self%check_influences_sameas( &
                            watersheds(i)%influences%gwi(j)%halflife_rise%time, &
                            j, error)
                        if (allocated(error)) return
                    enddo
                endif
            endif
        enddo

        ! Check data
        if ((.not.allocated(self%inputc%groundwaterobs%data)) .and. &
            (.not. allocated(self%inputc%riverobs%data))) then
            call make_error(error, "Observations needed for optimization.")
            return
        endif

        if (allocated(tmp)) deallocate(tmp)
        allocate(tmp(self%watershed_tree%nwatershed))
        tmp = watersheds%river%weight
        if (any(tmp /= 0.) .and. &
            (.not. allocated(self%inputc%riverobs%data))) then
            call make_error(error, "River observations needed for optimization.")
            return
        endif

        tmp = watersheds%gw%weight
        if (any(tmp /= 0.) .and. &
            (.not. allocated(self%inputc%groundwaterobs%data))) then
            call make_error(error, "Groundwater observations needed for optimization.")
            return
        endif

        ! Adjust opti values
        do i = 1, self%watershed_tree%nwatershed
            if(watersheds(i)%gw%storage%regression .and. &
                (watersheds(i)%gw%storage%coefficient%opti)) then
                watersheds(i)%gw%storage%opti_regression = .true.
                watersheds(i)%gw%storage%coefficient%opti = .false.
            endif
            ! No area corrections if area is optimized by regression
            if (watersheds(i)%river%area%opti) then
                watersheds(i)%correction%area%value = 1.0
                watersheds(i)%correction%area%opti = .false.
            endif
        enddo

        if (.not. allocated(self%inputc%riverpumping%data)) then
            watersheds%pumping%river%coefficient%opti = .false.
            watersheds%pumping%river%halflife_fall%time%opti = .false.
            watersheds%pumping%river%halflife_rise%time%opti = .false.
        endif

        if (.not. allocated(self%inputc%groundwaterpumping%data)) then
            watersheds%pumping%gw%coefficient%opti = .false.
            watersheds%pumping%gw%halflife_fall%time%opti = .false.
            watersheds%pumping%gw%halflife_rise%time%opti = .false.
        endif

        if (allocated(self%inputc%gwinfluence)) then
            do i = 1, self%watershed_tree%tsizes%nmax_infl
                if (.not. allocated(self%inputc%gwinfluence(i)%data)) then
                    do j = 1, self%watershed_tree%nwatershed
                        watersheds(j)%influences%gwi(i)%coefficient%opti = .false.
                        watersheds(j)%influences%gwi(i)%halflife_fall%time%opti = .false.
                        watersheds(j)%influences%gwi(i)%halflife_rise%time%opti = .false.
                    enddo
                endif
            enddo
        endif

        ! Adjust opti for snow
        if (.not. allocated(self%inputc%temperature%data)) then
            watersheds%snow%correction%temperature%opti = .false.
            watersheds%snow%correction%evaporation%opti = .false.
            watersheds%snow%correction%rainfall_melting%opti = .false.
            watersheds%snow%degree_day%coefficient%opti = .false.
            watersheds%snow%degree_day%temperature%opti = .false.
            watersheds%snow%max_retention%opti = .false.
            watersheds%snow%soil_melting%opti = .false.
        endif

        ! Transformation of riverobs
        if (allocated(self%inputc%riverobs%data)) then
            self%riverobs = self%inputc%riverobs
            call self%riverobs%transform(self%opt%transformation)
        endif

        ! Watersheds mask to optimize
        if (allocated(self%mask_watershed)) deallocate(self%mask_watershed)
        allocate(self%mask_watershed(self%watershed_tree%nwatershed))
        self%mask_watershed = .true.

        where(watersheds%is_confluence) self%mask_watershed = .false.

        call self%init_param()

        ! Reset maximum values of reservoirs
        self%watershed_tree%watersheds%thornthwaite%sw_max = 0.0
        self%watershed_tree%watersheds%edijatno%sw_max = 0.0
        self%watershed_tree%watersheds%transfer%h_max = 0.0
        do i = 1, self%watershed_tree%nwatershed
            do j = 1, size(self%watershed_tree%watersheds(i)%gw%res)
                self%watershed_tree%watersheds(i)%gw%res(j)%h_max = 0.0
            enddo
        enddo

        ! Allocate watersheds id index sorted in reverse order
        ! Used in set_param_sameas_values
        allocate(id_watersheds(self%watershed_tree%nwatershed))
        id_watersheds = self%watershed_tree%watersheds%id_watershed
        allocate(self%id_sort(self%watershed_tree%nwatershed))
        self%id_sort = 0.0

        call sort_index(id_watersheds, self%id_sort, reverse=.true.)

        end associate
    end subroutine

    subroutine init_param(self)
        class(opti_simulation), intent(inout) :: self

        integer, allocatable :: npara(:)
        integer :: n
        integer :: i, j, k
        integer :: ibas
        integer :: start
        integer :: end

        associate(w => self%watershed_tree%watersheds)

        n = self%watershed_tree%nwatershed - self%watershed_tree%nconfl
        allocate(npara(n))
        do i = 1, n
            npara(i) = ntotal_param
            do j = 1, size(w(i)%gw%res)
                npara(i) = npara(i) + ntotal_gw
            enddo
            if (self%watershed_tree%tsizes%nmax_infl > 0) then
                do j = 1, self%watershed_tree%tsizes%nmax_infl
                    npara(i) = npara(i) + ntotal_infl 
                enddo
            endif
        enddo

        if (allocated(self%param)) deallocate(self%param)
        allocate(self%param(sum(npara)))

        if (allocated(self%reg_opti_save)) deallocate(self%reg_opti_save)
        n = ntotal_reg + self%watershed_tree%tsizes%nmax_infl
        allocate(self%reg_opti_save(self%watershed_tree%nwatershed * n))

        self%param%par = parameter()
        ! Transfer parameters from simulation to param.
        call self%get_param()

        ! Adjust opti according to sameas and adjust values 
        ! according to lower and upper bounds.
        call self%set_param_opti_and_bounds()

        ! Save optimization flags before defining id_watershed
        self%param%opti_save = self%param%par%opti
        start = 1
        end = 0
        i = 1
        n = 0
        ! Define param_id_watershed (id_watershed, indice of npara)
        ! It does not change for the rest of the simulation
        do ibas = 1, self%watershed_tree%nwatershed
            n = n + 1
            self%reg_opti_save(n) = w(ibas)%gw%base_level%opti
            n = n + 1
            self%reg_opti_save(n) = w(ibas)%gw%storage%opti_regression
            n = n + 1
            self%reg_opti_save(n) = w(ibas)%river%area%opti
            n = n + 1
            self%reg_opti_save(n) = w(ibas)%river%exchange_riverflow%opti
            n = n + 1
            self%reg_opti_save(n) = w(ibas)%pumping%gw%coefficient%opti
            n = n + 1
            self%reg_opti_save(n) = w(ibas)%pumping%river%coefficient%opti
            if (self%watershed_tree%tsizes%nmax_infl > 0) then
                do j = 1, self%watershed_tree%tsizes%nmax_infl
                    n = n + 1
                    self%reg_opti_save(n) = w(ibas)%influences%gwi(j)%coefficient%opti
                enddo
            endif
            self%param(i)%id_watershed = 0
            self%param(i)%id_local_par = 0
            if (.not. self%watershed_tree%watersheds(ibas)%is_confluence) then
                if (i >= 2) then
                    start = start + npara(i-1)
                endif
                end = end + npara(i)
                self%param(start:end)%id_watershed = self%watershed_tree%watersheds(ibas)%id_watershed
                self%param(start:end)%id_local_par = [(k, k = 1, npara(i))]
                i = i + 1
            endif
        enddo

        end associate
    end subroutine

    subroutine set_param_opti_and_bounds(self)
        class(opti_simulation), intent(inout) :: self

        associate(param => self%param%par)

        where(param%sameas /= 0) param%opti = .false.
        where(param%opti)
            where(param%value < param%lower) &
                param%value = param%lower + 1e-4
            where(param%value > param%upper) &
                param%value = param%upper - 1e-4
        end where

        end associate
    end subroutine

    subroutine set_param_sameas_values(self)
        class(opti_simulation), intent(inout) :: self

        integer :: i, j
        integer(int_index) :: k
        integer :: id_bas, id_par
        integer :: iloc
        logical, allocatable :: mask(:)

        allocate(mask(size(self%param)))

        do i = 1, self%watershed_tree%nwatershed
            k = self%id_sort(i)
            if (.not. self%watershed_tree%watersheds(k)%is_confluence) then
                id_bas = self%watershed_tree%watersheds(k)%id_watershed
                do j = 1, size(self%param)
                    if (self%param(j)%par%sameas == id_bas) then
                        id_par = self%param(j)%id_local_par
                        ! Look fo the indice iloc in param that corresponds
                        ! to (id_bas, id_par)
                        mask = .false.
                        where((self%param%id_watershed == id_bas) .and. &
                            (self%param%id_local_par == id_par)) mask = .true.
                        iloc = findloc(mask, .true., dim=1)
                        ! iloc could be equal to j if parameter of watershed sameas itself
                        if ((iloc > 0) .and. (iloc /= j)) then
                            self%param(j)%par%value = self%param(iloc)%par%value
                        endif
                    endif
                enddo
            endif
        enddo
    end subroutine

    subroutine update_mask(self, mask, error)
        class(opti_simulation), intent(inout) :: self
        logical, intent(inout) :: mask(:)
        type(toml_error), allocatable, intent(out) :: error

        integer :: i
        integer :: id_bas, itmp
        integer :: ngw, nriv

        associate(watersheds => self%watershed_tree%watersheds)

        f1_prec = +1e+10

        where(watersheds%is_confluence) mask = .false.

        ngw = 0
        nriv = 0
        ! Filter by selected watersheds to optimize
        if (allocated(self%opt%selected_watersheds)) then
            do i = 1, self%watershed_tree%nwatershed
                itmp = watersheds(i)%id_watershed
                if (mask(i) .and. (all(self%opt%selected_watersheds /= itmp))) then
                    mask(i) = .false.
                endif
            enddo
        endif

        do i = 1, self%watershed_tree%nwatershed
            if (mask(i)) then
                if (watersheds(i)%river%weight /= 0) nriv = nriv + 1
                if (watersheds(i)%gw%weight /= 0) ngw = ngw + 1
            endif
        enddo

        if ((nriv == 0) .and. (ngw == 0)) then
            call make_error(error, &
                'No watersheds to optimize.' &
            )
            return
        endif

        ! Set index of mask_watershed
        call self%set_mask_index_watershed( &
            self%mask_index_watershed%riv, watersheds%river%weight, &
            mask, nriv &
        )
        call self%set_mask_index_watershed( &
            self%mask_index_watershed%gw, watersheds%gw%weight, &
            mask, ngw &
        )
        
        ! Check observation
        call self%check_opti_obs( &
            self%mask_index_watershed%riv, &
            watersheds%river%weight, &
            self%inputc%riverobs, &
            error &
        )
        if (allocated(error)) return
        call self%check_opti_obs( &
            self%mask_index_watershed%gw, &
            watersheds%gw%weight, &
            self%inputc%groundwaterobs, &
            error &
        )
        if (allocated(error)) return

        ! simulation => param
        call self%get_param()

        ! Set opti to false if mask_watershed is false.
        do i = 1, self%watershed_tree%nwatershed
            if (.not. mask(i)) then
                id_bas = watersheds(i)%id_watershed
                where(self%param%id_watershed == id_bas) self%param%par%opti = .false.
                watersheds(i)%gw%base_level%opti = .false.
                watersheds(i)%gw%storage%opti_regression = .false.
                watersheds(i)%river%area%opti = .false.
                watersheds(i)%river%exchange_riverflow%opti = .false.
                watersheds(i)%pumping%gw%coefficient%opti = .false.
                watersheds(i)%pumping%river%coefficient%opti = .false.
                if (self%watershed_tree%tsizes%nmax_infl > 0) then
                    watersheds(i)%influences%gwi%coefficient%opti = .false.
                endif
            endif
        enddo

        self%n = count(self%param%par%opti)
        if (self%n == 0) then
            call make_error(error, &
                'No parameters to optimize.' &
            )
            return
        endif

        ! Equalize values according to sameas 
        call self%set_param_sameas_values()

        ! param => simulation
        call self%set_param()

        self%mask_watershed = mask

        end associate
    end subroutine

    subroutine set_mask_index_watershed(self, indexes, weights, mask, n)
        class(opti_simulation), intent(inout) :: self
        integer, allocatable, intent(out) :: indexes(:)
        real, intent(in) :: weights(:)
        logical, intent(in) :: mask(:)
        integer, intent(in) :: n

        integer :: i, m

        associate(watersheds => self%watershed_tree%watersheds)


        if (allocated(indexes)) deallocate(indexes)
        if (n > 0 ) then
            allocate(indexes(n))
            m = 0
            do i = 1, self%watershed_tree%nwatershed
                if (mask(i)) then
                    if (weights(i) /= 0) then
                        m = m + 1
                        indexes(m) = i
                    endif
                endif
            enddo
        endif

        end associate
    end subroutine

    subroutine check_opti_obs(self, indexes, weights, obs, error)
        class(opti_simulation), intent(inout) :: self
        integer, allocatable, intent(in) :: indexes(:)
        real, intent(in) :: weights(:)
        type(input), intent(in) :: obs
        type(toml_error), allocatable, intent(out) :: error

        integer :: i
        integer :: nriv
        character(len=:), allocatable :: message
        character(len=1000) :: yywatershed
        logical :: skip
        real, allocatable :: tmp(:)
        real, allocatable :: tmp2(:, :)

        skip = .false.

        associate(w => self%watershed_tree%watersheds)

        if (allocated(indexes)) then
            nriv = size(indexes)
            if (allocated(tmp)) deallocate(tmp)
            allocate(tmp(size(indexes)))
            tmp = weights(indexes)
            if (allocated(tmp2)) deallocate(tmp2)
            allocate(tmp2(self%iopti_end - self%iopti_start + 1, nriv))
            tmp2 = obs%data( &
                self%iopti_start:self%iopti_end, indexes &
            )

            if (all(tmp == 0.)) then
                message = "All river weights are equal to zero for optimization of watersheds:"
                do i = 1, nriv
                    write(yywatershed, '(X, I0)') indexes(i)
                    message = message // trim(yywatershed)
                enddo
                call make_error(error, trim(message))
                return
            endif

            do i = 1, nriv
                if (tmp(i) /= 0.) then
                    if (all(tmp2(:, i) == obs%nodata)) then
                        skip = .true.
                        exit
                    endif
                endif
            enddo

            if (skip) then
                message = 'Observations unavailable for optimization of watershed :'
                write(yywatershed, '(X, I0)') indexes(i)
                message = message // trim(yywatershed)
                call make_error(error, trim(message))
                return
            endif
        endif

        end associate
    end subroutine

    subroutine get_param(self)
        class(opti_simulation), intent(inout) :: self

        integer :: i, k
        integer :: nres
        integer :: itmp

        associate( &
            w => self%watershed_tree%watersheds, &
            param => self%param%par &
        )

        itmp = 0
        do i = 1, self%watershed_tree%nwatershed
            nres = size(self%watershed_tree%watersheds(i)%gw%res)
            if (self%mask_watershed(i)) then
                call self%get_inc_par(itmp, w(i)%correction%rainfall)
                call self%get_inc_par(itmp, w(i)%correction%pet)
                call self%get_inc_par(itmp, w(i)%correction%area)
                ! Multiply by 10 for increasing amplitude
                ! during optimization
                param(itmp) = param(itmp) * 10.
                call self%get_inc_par(itmp, w(i)%river%concentration%time)
                call self%get_inc_par(itmp, w(i)%river%propagation%time)
                call self%get_inc_par(itmp, w(i)%thornthwaite%capacity)
                call self%get_inc_par(itmp, w(i)%edijatno%capacity)
                call self%get_inc_par(itmp, w(i)%pumping%river%halflife_rise%time)
                !param(itmp) = param(itmp) * 10.
                call self%get_inc_par(itmp, w(i)%pumping%river%halflife_fall%time)
                !param(itmp) = param(itmp) * 10.
                call self%get_inc_par(itmp, w(i)%pumping%gw%halflife_rise%time)
                !param(itmp) = param(itmp) * 10.
                call self%get_inc_par(itmp, w(i)%pumping%gw%halflife_fall%time)
                !param(itmp) = param(itmp) * 10.
                call self%get_inc_par(itmp, w(i)%transfer%halflife%time)
                call self%get_inc_par(itmp, w(i)%transfer%runoffseepage)
                call self%get_inc_par(itmp, w(i)%transfer%overflow%threshold)
                call self%get_inc_par(itmp, w(i)%transfer%overflow%halflife%time)
                call self%get_inc_par(itmp, w(i)%gw%storage%coefficient)
                ! Multiply by 10 for increasing amplitude
                ! during optimization
                param(itmp) = param(itmp) * 10.
                call self%get_inc_par(itmp, w(i)%snow%max_retention)
                call self%get_inc_par(itmp, w(i)%snow%soil_melting)
                call self%get_inc_par(itmp, w(i)%snow%correction%temperature)
                call self%get_inc_par(itmp, w(i)%snow%correction%evaporation)
                call self%get_inc_par(itmp, w(i)%snow%correction%rainfall_melting)
                call self%get_inc_par(itmp, w(i)%snow%degree_day%coefficient)
                call self%get_inc_par(itmp, w(i)%snow%degree_day%temperature)
                do k = 1, nres
                    call self%get_inc_par(itmp, w(i)%gw%res(k)%halflife%tdrain)
                    call self%get_inc_par(itmp, w(i)%gw%res(k)%halflife%tbaseflow)
                    call self%get_inc_par(itmp, w(i)%gw%res(k)%exchanges)
                    call self%get_inc_par(itmp, w(i)%gw%res(k)%overflow%halflife%time)
                    call self%get_inc_par(itmp, w(i)%gw%res(k)%overflow%threshold)
                enddo
                if (self%watershed_tree%tsizes%nmax_infl > 0) then
                    do k = 1, self%watershed_tree%tsizes%nmax_infl
                        call self%get_inc_par(itmp, w(i)%influences%gwi(k)%halflife_fall%time)
                        !param(itmp) = param(itmp) * 10.
                        call self%get_inc_par(itmp, w(i)%influences%gwi(k)%halflife_rise%time)
                        !param(itmp) = param(itmp) * 10.
                    enddo
                endif
            else
                itmp = itmp + ntotal_param + nres * ntotal_gw + &
                    ntotal_infl * self%watershed_tree%tsizes%nmax_infl
            endif
        enddo
        end associate
    end subroutine 

    subroutine get_inc_par(self, n, par)
        class(opti_simulation), intent(inout) :: self
        integer, intent(inout) :: n
        type(parameter), intent(in) :: par

        n = n + 1
        self%param(n)%par = par
    end subroutine

    subroutine set_param(self)
        class(opti_simulation), intent(inout) :: self

        integer :: i, k
        integer :: nres
        integer :: itmp

        associate( &
            w => self%watershed_tree%watersheds, &
            param => self%param%par &
        )

        itmp = 0
        do i = 1, self%watershed_tree%nwatershed
            nres = size(self%watershed_tree%watersheds(i)%gw%res)
            if (self%mask_watershed(i)) then
                call self%set_inc_par(itmp, w(i)%correction%rainfall)
                call self%set_inc_par(itmp, w(i)%correction%pet)
                ! Divide by 10 for coming back to true value
                param(itmp + 1) = param(itmp + 1) * (1 / 10.)
                call self%set_inc_par(itmp, w(i)%correction%area)
                call self%set_inc_par(itmp, w(i)%river%concentration%time)
                call self%set_inc_par(itmp, w(i)%river%propagation%time)
                call self%set_inc_par(itmp, w(i)%thornthwaite%capacity)
                call self%set_inc_par(itmp, w(i)%edijatno%capacity)
                !param(itmp + 1) = param(itmp + 1) * (1 / 10.)
                call self%set_inc_par(itmp, w(i)%pumping%river%halflife_rise%time)
                !param(itmp + 1) = param(itmp + 1) * (1 / 10.)
                call self%set_inc_par(itmp, w(i)%pumping%river%halflife_fall%time)
                !param(itmp + 1) = param(itmp + 1) * (1 / 10.)
                call self%set_inc_par(itmp, w(i)%pumping%gw%halflife_rise%time)
                !param(itmp + 1) = param(itmp + 1) * (1 / 10.)
                call self%set_inc_par(itmp, w(i)%pumping%gw%halflife_fall%time)
                call self%set_inc_par(itmp, w(i)%transfer%halflife%time)
                call self%set_inc_par(itmp, w(i)%transfer%runoffseepage)
                call self%set_inc_par(itmp, w(i)%transfer%overflow%threshold)
                call self%set_inc_par(itmp, w(i)%transfer%overflow%halflife%time)
                ! Divide by 10 for coming back to true value
                param(itmp + 1) = param(itmp + 1) * (1 / 10.)
                call self%set_inc_par(itmp, w(i)%gw%storage%coefficient)
                call self%set_inc_par(itmp, w(i)%snow%max_retention)
                call self%set_inc_par(itmp, w(i)%snow%soil_melting)
                call self%set_inc_par(itmp, w(i)%snow%correction%temperature)
                call self%set_inc_par(itmp, w(i)%snow%correction%evaporation)
                call self%set_inc_par(itmp, w(i)%snow%correction%rainfall_melting)
                call self%set_inc_par(itmp, w(i)%snow%degree_day%coefficient)
                call self%set_inc_par(itmp, w(i)%snow%degree_day%temperature)
                do k = 1, nres
                    call self%set_inc_par(itmp, w(i)%gw%res(k)%halflife%tdrain)
                    call self%set_inc_par(itmp, w(i)%gw%res(k)%halflife%tbaseflow)
                    call self%set_inc_par(itmp, w(i)%gw%res(k)%exchanges)
                    call self%set_inc_par(itmp, w(i)%gw%res(k)%overflow%halflife%time)
                    call self%set_inc_par(itmp, w(i)%gw%res(k)%overflow%threshold)
                enddo
                if (self%watershed_tree%tsizes%nmax_infl > 0) then
                    do k = 1, self%watershed_tree%tsizes%nmax_infl
                        !param(itmp + 1) = param(itmp + 1) * (1 / 10.)
                        call self%set_inc_par(itmp, w(i)%influences%gwi(k)%halflife_fall%time)
                        !param(itmp + 1) = param(itmp + 1) * (1 / 10.)
                        call self%set_inc_par(itmp, w(i)%influences%gwi(k)%halflife_rise%time)
                    enddo
                endif
            else
                itmp = itmp + ntotal_param + nres * ntotal_gw + &
                    ntotal_infl * self%watershed_tree%tsizes%nmax_infl
            endif
        enddo

        end associate
    end subroutine

    subroutine set_inc_par(self, n, par)
        class(opti_simulation), intent(inout) :: self
        integer, intent(inout) :: n
        type(parameter), intent(inout) :: par

        n = n + 1
        par = self%param(n)%par
    end subroutine

    subroutine get_param_opti(self, param_opti)
        class(opti_simulation), intent(inout) :: self
        type(parameter), intent(out) :: param_opti(:)

        integer :: i, j

        associate(param => self%param%par)

        j = 1
        do i = 1, size(param)
            if (param(i)%opti) then
                param_opti(j) = param(i)
                j = j + 1
            endif
        enddo

        end associate
    end subroutine

    subroutine set_param_opti(self, param_opti)
        class(opti_simulation), intent(inout) :: self
        type(parameter), intent(in):: param_opti(:)

        integer :: i, j

        associate(param => self%param%par)

        j = 1
        do i = 1, size(param)
            if (param(i)%opti) then
                param(i) = param_opti(j)
                j = j + 1
            endif
        enddo

        end associate
    end subroutine

    subroutine foptim(self, xpar, iter, f1, xprim)
        class(opti_simulation), intent(inout) :: self
        type(parameter), intent(in) :: xpar(:)
        integer, intent(in) :: iter
        real, intent(out) :: f1
        type(parameter), intent(inout) :: xprim(:)

        type(states_collection) :: init_spinup_states
        type(states_collection) :: init_states
        type(tree) :: tree_save

        tree_save = self%watershed_tree

        if (iter > 0) then
            ! Transfer from xpar(:) to param(:) (only optimized values)
            call self%set_param_opti(xpar)
            ! Equalize values according to sameas for param(:)
            call self%set_param_sameas_values()
            ! Transfer parameters from param(:) to simulation
            call self%set_param()
        endif

        ! Init output to zeros
        call self%outputc%init_to_zeros()

        ! Init parameters 
        ! No init area since area_cor modified in local_run_opti
        call self%init_parameters(init_area=.false.) 
        self%flow = 0.0
        self%flow_local = 0.0

        ! Init states
        if (iter > 0) then
            call init_states%allocate_states( &
                self%watershed_tree%nwatershed, &
                self%watershed_tree%tsizes &
            )
            call init_states%set_from_another_states(self%init_states)
        else
            init_states = self%init_states
        endif

        ! Run
        self%local_run => local_run_standard
        call self%apply_spinup(init_states, init_spinup_states)
        self%local_run => local_run_opti
        call self%set_states(init_spinup_states, self%sim_opts%istarting_date - 1)
        call self%run_strahler( &
            self%sim_opts%istarting_date, &
            self%ntimestep &
        )

        ! Set threshold effect only for parameter opti = True
        ! inside simulation (not in param)
        call self%threshold_effect()

        ! Transfer parameters from simulation to param(:)
        call self%get_param()

        ! Transfer optimized parameters from param(:) to xprim(:)
        call self%get_param_opti(xprim)
        if (self%opt%objective_function == 'nse') then
            call self%get_objective(f1, nse)
        else if (self%opt%objective_function == 'kge') then
            call self%get_objective(f1, kge)
        else if (self%opt%objective_function == 'kge_2012') then
            call self%get_objective(f1, kge_2012)
        endif

        ! Gain
        if (f1 >= f1_prec + 1e-6) then
            ! No gain so we take the previous parameters
            ! Already done in rosenbrock but usefull for regression parameters
            self%watershed_tree = tree_save
        else
            f1_prec = f1
        endif

        if (self%opt%verbose) then
            print "(A10, I0, A23, F9.6)", "Iteration ", iter, ": objective function = ", -f1_prec
        endif
    end subroutine

    subroutine return_iopti(self, date, iopti)
        class(opti_simulation), intent(inout) :: self
        integer(i8), intent(in) :: date
        integer, intent(out) :: iopti

        integer :: iopti_gw
        integer :: iopti_river

        integer(i8) :: ii

        iopti = -1
        iopti_gw = 0
        iopti_river = 0

        if (date /= huge(ii)) then
            if (allocated(self%inputc%riverobs%dates)) then
                iopti_river = findloc( &
                    self%inputc%riverobs%dates%date_sec, date, dim=1 &
                )
            endif

            if (allocated(self%inputc%groundwaterobs%dates)) then
                iopti_gw = findloc( &
                    self%inputc%groundwaterobs%dates%date_sec, &
                    date, dim=1 &
                )
            endif

            iopti = max(iopti_river, iopti_gw)
        endif
    end subroutine

    subroutine check_groundwater_sameas(self, par, ires, error)
        class(opti_simulation), intent(inout) :: self
        type(parameter), intent(in) :: par
        integer, intent(in) :: ires
        type(toml_error), allocatable, intent(out) :: error

        integer :: iloc
        integer :: id

        id = par%sameas
        iloc = findloc(self%watershed_tree%watersheds%id_watershed, id, dim=1)
        if (iloc /= 0) then
            if (ires > size(self%watershed_tree%watersheds(iloc)%gw%res)) then
                call make_error( &
                    error, "Unknown sameas id in groundwater parameters." &
                )
                return
            endif
        endif
    end subroutine

    subroutine check_influences_sameas(self, par, ires, error)
        class(opti_simulation), intent(inout) :: self
        type(parameter), intent(in) :: par
        integer, intent(in) :: ires
        type(toml_error), allocatable, intent(out) :: error

        integer :: iloc
        integer :: id

        id = par%sameas
        iloc = findloc(self%watershed_tree%watersheds%id_watershed, id, dim=1)
        if (iloc /= 0) then
            if (ires > size(self%watershed_tree%watersheds(iloc)%influences%gwi)) then
                call make_error( &
                    error, "Unknown sameas id in groundwater parameters." &
                )
                return
            endif
        endif
    end subroutine

    subroutine get_objective(self, objective, fobj_riv)
        class(opti_simulation), intent(inout) :: self
        real, intent(inout) :: objective
        procedure(objective_function) :: fobj_riv
        real, allocatable :: na_river(:)
        real, allocatable :: na_gw(:)
        type(output) :: tmp_out

        real :: tmp

        associate(bas => self%watershed_tree%watersheds, &
            oc => self%outputc, &
            ic => self%inputc)
        
        tmp = 0
        objective = 0
        allocate(na_gw(self%watershed_tree%nwatershed))
        allocate(na_river(self%watershed_tree%nwatershed))

        if (allocated(self%mask_index_watershed%riv)) then
            tmp_out = oc%riverflow
            call tmp_out%transform(self%opt%transformation)
            ! na_river only computed for mask_index_watershed
            na_river = fobj_riv( &
                self%riverobs%data( &
                    self%iopti_start:self%iopti_end, self%mask_index_watershed%riv &
                ), &
                tmp_out%data( &
                    self%iopti_start:self%iopti_end, self%mask_index_watershed%riv &
                ), &
                self%riverobs%nodata &
            )
            tmp = tmp + sum(bas(self%mask_index_watershed%riv)%river%weight, mask=na_river /= 1e+20)
        endif
            
        if (allocated(self%mask_index_watershed%gw)) then
            tmp_out = oc%watertable
            ! na_gw only computed for mask_index_watershed
            na_gw = nse( &
                ic%groundwaterobs%data( &
                    self%iopti_start:self%iopti_end, self%mask_index_watershed%gw &
                ), &
                tmp_out%data( &
                    self%iopti_start:self%iopti_end, self%mask_index_watershed%gw &
                ), &
                ic%groundwaterobs%nodata &
            )
            tmp = tmp +  sum(bas(self%mask_index_watershed%gw)%gw%weight, mask=na_gw /= 1e+20)
        endif

        if (allocated(self%mask_index_watershed%riv)) then
            objective = objective - &
                sum( &
                    na_river * bas(self%mask_index_watershed%riv)%river%weight / tmp, &
                    mask=na_river /= 1e+20 &
                )
        endif

        if (allocated(self%mask_index_watershed%gw)) then
            objective = objective - &
                sum( &
                    na_gw * bas(self%mask_index_watershed%gw)%gw%weight / tmp, &
                    mask=na_gw /= 1e+20 &
                )
        endif

        end associate
    end subroutine

    subroutine threshold_effect(self)
        class(opti_simulation), intent(inout) :: self
        
        integer :: i, j

        associate(bas => self%watershed_tree%watersheds)
        do i = 1, self%watershed_tree%nwatershed
            associate(p => bas(i)%snow)
            if (p%correction%temperature%opti .and. (p%h_max <= 0.0)) then
                p%correction%temperature%value = max( &
                    -p%t_min + 0.05, p%correction%temperature%lower &
                )
            endif
            end associate

            call apply_threshold( &
                bas(i)%thornthwaite%capacity, bas(i)%thornthwaite%sw_max &
            )
            call apply_threshold( &
                bas(i)%transfer%overflow%threshold, bas(i)%transfer%h_max &
            )

            do j = 1, size(bas(i)%gw%res) 
                call apply_threshold( &
                    bas(i)%gw%res(j)%overflow%threshold, &
                    bas(i)%gw%res(j)%h_max &
                )
            enddo
        enddo    
        end associate
    end subroutine

    subroutine apply_threshold(par, val)
        type(parameter), intent(inout) :: par
        real, intent(inout) :: val

        if (par%opti) then
            if (val + 0.001 < par%value) then
                val = val - 0.03
            endif
            par%value = max(min(par%value, val), 0.0)
        endif
    end subroutine

    subroutine update_opti(self)
        class(opti_simulation), intent(inout) :: self

        integer :: i, j
        integer :: n

        ! simulation => param
        self%mask_watershed = .true.
        where(self%watershed_tree%watersheds%is_confluence) self%mask_watershed = .false.
        call self%get_param()

        self%param%par%opti = self%param%opti_save

        associate(w => self%watershed_tree%watersheds)

        n = 0
        do i = 1, self%watershed_tree%nwatershed
            n = n + 1
            w(i)%gw%base_level%opti = self%reg_opti_save(n)
            n = n + 1
            w(i)%gw%storage%opti_regression = self%reg_opti_save(n)
            n = n + 1
            w(i)%river%area%opti = self%reg_opti_save(n)
            n = n + 1
            w(i)%river%exchange_riverflow%opti = self%reg_opti_save(n)
            n = n + 1
            w(i)%pumping%gw%coefficient%opti = self%reg_opti_save(n)
            n = n + 1
            w(i)%pumping%river%coefficient%opti = self%reg_opti_save(n)
            if (self%watershed_tree%tsizes%nmax_infl > 0) then
                do j = 1, self%watershed_tree%tsizes%nmax_infl
                    n = n + 1
                    w(i)%influences%gwi(j)%coefficient%opti = self%reg_opti_save(n)
                enddo
            endif
        enddo

        ! param => simulation
        call self%set_param()

        end associate
    end subroutine

    subroutine set_opti_metrics(self)
        class(opti_simulation), intent(inout) :: self

        call self%compute_metrics( &
            self%outputc%metrics_opti_river, self%outputc%metrics_opti_gw, &
            istart=self%iopti_start, iend=self%iopti_end, lopti=.true. &
        )
    end subroutine
    
    subroutine local_run_opti(self, istart, iend, ibas)
        class(simulation), intent(inout) :: self
        integer, intent(in) :: istart
        integer, intent(in) :: iend
        integer, intent(in) :: ibas
        
        real, allocatable :: delayed_riverflow(:)

        real :: flow_loc
        real :: flow_out

        integer :: i

        allocate(delayed_riverflow(self%ntimestep))
        delayed_riverflow = 0.0

        associate( &
            watershed => self%watershed_tree%watersheds(ibas), &
            oc => self%outputc, &
            nconc => self%watershed_tree%tsizes%nmax_conc, &
            nprop => self%watershed_tree%tsizes%nmax_prop &
        )

        do i = istart, iend
            if (.not. watershed%is_confluence) then
                call self%production_function(i, ibas)
                call self%transfer_function(i, ibas)
            endif

            ! Update current time step
            call self%local_riverflow_sum(i, ibas, &
                self%flow_local(i, ibas)) ! No pumping

            ! Delay
            flow_loc = watershed%river%concentration%delayed_flow( &
                    self%flow_local(:, ibas), i, nconc)
            oc%riverflow_local%data(i, ibas) = flow_loc

            if (.not. watershed%is_confluence) then
                delayed_riverflow(i) = sum(self%delayed_upstream(i, ibas))
            endif
        enddo
        
        select type(self)
        class is (opti_simulation)
            if (allocated(self%inputc%riverobs%data)) then
                if ((watershed%river%weight > 0 ) .and. &
                    (.not. watershed%is_confluence)) then
                    call self%correlation_riverflow( &
                        ibas, &
                        self%inputc%riverobs%data(1:self%ntimestep, ibas) - delayed_riverflow, &
                        self%inputc%riverobs%nodata &
                    )
                endif
            endif

            if (allocated(self%inputc%groundwaterobs%data)) then
                if ((watershed%gw%weight > 0 ) .and. &
                    (.not. watershed%is_confluence)) then
                    call self%correlation_watertable( &
                        ibas, &
                        self%inputc%groundwaterobs%data(1:self%ntimestep, ibas), &
                        self%inputc%groundwaterobs%nodata &
                    )
                endif
            endif
        end select

        ! Update area_corr since area parameter can eventually been
        ! modified during regression
        watershed%river%area_corr = watershed%river%area%value * &
            watershed%correction%area%value

        do i = istart, iend
            ! Update outlet riverflow
            if (watershed%is_confluence) then
                ! No delay
                flow_out = sum(self%flow(i, watershed%iupstream))
            else
                flow_loc = watershed%river%area_corr * 1e+3 * oc%riverflow_local%data(i, ibas) / self%deltat! mm/dt => m3/s and km2 => m2
                flow_out = flow_loc + delayed_riverflow(i)
            endif
            call self%riverflow_sum(i, ibas, flow_out) ! Intantaneous m3/s
            oc%riverflow%data(i, ibas) = flow_out
            self%flow(i, ibas) = flow_out 
            call self%watertable_simulation(i, ibas)
        enddo

        end associate

    end subroutine

    subroutine correlation_riverflow(self, ibas, y, nodata)
        class(opti_simulation), intent(inout) :: self
        integer, intent(in) :: ibas
        real, intent(in) :: y(:)
        real, intent(in) :: nodata

        type(ridge_regression) :: ridge
        real, allocatable :: tmp(:)
        integer :: n, m
        integer :: i
        integer :: ipos_area
        integer :: ipos_pump_coef
        integer :: ipos_min_flow
        real :: r
        type(pumping_reservoir) :: pump_res
        
        real, allocatable :: riverpumping(:)

        associate( &
            watershed => self%watershed_tree%watersheds(ibas), &
            dt => self%deltat, &
            oc => self%outputc &
        )

        ipos_area = 0
        ipos_pump_coef = 0
        ipos_min_flow = 0
        n = 0

        if (watershed%river%area%opti) then
            n = n + 1
            ipos_area = n
        endif
        if (watershed%pumping%river%coefficient%opti) then
            n = n + 1
            ipos_pump_coef = n
        endif
        if (watershed%river%exchange_riverflow%opti) then
            n = n + 1
            ipos_min_flow = n
        endif

        if (n == 0) then
            return
        endif
        
        m = count((y(self%iopti_start:self%iopti_end) /= nodata))

        allocate(ridge%x(n))
        do i = 1, n
            allocate(ridge%x(i)%value(m))
        enddo
        allocate(ridge%y%value(m))
        allocate(ridge%ys%value(m))
        allocate(ridge%s(n))
        allocate(tmp(m))

        ridge%y%value = pack(y(self%iopti_start:self%iopti_end), &
            y(self%iopti_start:self%iopti_end) /= nodata)

        tmp = pack( &
                oc%riverflow_local%data( &
                    self%iopti_start:self%iopti_end, ibas &
                ), y(self%iopti_start:self%iopti_end) /= nodata &
            )
        if (ipos_area > 0) then
            ridge%x(ipos_area)%value = tmp
        else
            ! If no area optimization, remove the contribution
            ridge%y%value = ridge%y%value - &
                watershed%river%area%value * 1e+3 * tmp / real(dt) ! mm/dt => m3/s and km2 => m2
        endif

        if (allocated(self%inputc%riverpumping%data)) then
            pump_res = watershed%pumping%river
            call pump_res%set_states_to_zeros()
            allocate(riverpumping(size(self%inputc%riverpumping%data, dim=1)))
            riverpumping = 0.0
            do i = self%sim_opts%istarting_date, self%ntimestep
                call pump_res%pumping_budget( &
                    self%inputc%riverpumping%data(i, ibas), riverpumping(i) &
                )
            enddo
            tmp = pack( &
                riverpumping(self%iopti_start:self%iopti_end), &
                y(self%iopti_start:self%iopti_end) /= nodata &
            )
            if (ipos_pump_coef > 0) then
                ridge%x(ipos_pump_coef)%value = tmp
            else
            ! If no coefficient optimization, remove the contribution
                ridge%y%value = ridge%y%value - watershed%pumping%river%coefficient%value * tmp
            endif
        endif

        if (ipos_min_flow > 0) then
            ridge%x(ipos_min_flow)%value = [(1, i=1, m)]
        else
            ridge%y%value = ridge%y%value - watershed%river%exchange_riverflow%value
        endif

        if ((ipos_area == 0) .and. (ipos_pump_coef == 0) .and. (ipos_min_flow > 0)) then
            ridge%s(ipos_min_flow) = sum(ridge%y%value) / size(ridge%y%value)
        else
            call ridge%standardize()
            if (.not. all(ridge%x%std == 0)) then
                ! Not possible if infinite slope
                if ((ipos_area > 0) .and. (ipos_pump_coef > 0)) then
                    call ridge%k_fold_cross_validation(r)
                else if ((ipos_area > 0) .or. (ipos_pump_coef > 0)) then
                    call ridge%quasi_newton_ridge(0., 0., 0, r)
                endif
            endif
            call ridge%destandardize()
        endif

        if (watershed%river%area%opti) then
            watershed%river%area%value = ridge%s(ipos_area)  * 1e-3 * real(dt) ! m3/mm to km2
        endif
        if (watershed%river%exchange_riverflow%opti) then
            watershed%river%exchange_riverflow%value = max(ridge%s(ipos_min_flow), 0.)
        endif
        if (watershed%pumping%river%coefficient%opti) then
            watershed%pumping%river%coefficient%value = ridge%s(ipos_pump_coef)
        endif

        end associate
    end subroutine

    subroutine correlation_watertable(self, ibas, y, nodata)
        class(opti_simulation), intent(inout) :: self
        integer, intent(in) :: ibas
        real, intent(in) :: y(:)
        real, intent(in) :: nodata

        type(ridge_regression) :: ridge
        real, allocatable :: tmp(:)
        integer :: n, m
        integer :: acoef ! Regression coefficients
        integer :: i, j
        integer :: ipos_storage
        integer :: ipos_base_level
        integer :: ipos_pump_coef
        integer, allocatable :: ipos_infl_coef(:)
        real :: r
        real, allocatable :: gwpumping(:)
        type(pumping_reservoir) :: pump_res

        associate( &
            watershed => self%watershed_tree%watersheds(ibas), &
            nres => self%watershed_tree%watersheds(ibas)%gw%observed_reservoir, &
            oc => self%outputc &
        )

        ipos_storage = 0
        ipos_base_level = 0
        ipos_pump_coef = 0
        if (self%watershed_tree%tsizes%nmax_infl > 0) then
            allocate(ipos_infl_coef(self%watershed_tree%tsizes%nmax_infl))
            ipos_infl_coef = 0 
        endif
        n = 0
        acoef = 0

        if (watershed%gw%storage%opti_regression) then
            n = n + 1
            acoef = acoef + 1
            ipos_storage = n
        endif
        if (watershed%pumping%gw%coefficient%opti) then
            n = n + 1
            acoef = acoef + 1
            ipos_pump_coef = n
        endif
        if (watershed%gw%base_level%opti) then
            n = n + 1
            ipos_base_level = n
        endif
        if (self%watershed_tree%tsizes%nmax_infl > 0) then
            do i = 1, self%watershed_tree%tsizes%nmax_infl
                if (watershed%influences%gwi(i)%coefficient%opti) then
                    n = n + 1
                    acoef = acoef + 1
                    ipos_infl_coef(i) = n
                endif
            enddo
        endif

        if (n == 0) return
        
        m = count((y(self%iopti_start:self%iopti_end) /= nodata))

        allocate(ridge%x(n))
        do i = 1, n
            allocate(ridge%x(i)%value(m))
        enddo
        allocate(ridge%y%value(m))
        allocate(ridge%ys%value(m))
        allocate(ridge%s(n))
        allocate(tmp(m))

        ! Observations
        ridge%y%value = pack(y(self%iopti_start:self%iopti_end), &
            y(self%iopti_start:self%iopti_end) /= nodata)

        ! GW reservoir level
        tmp = pack( &
            oc%gw_state(nres)%data(self%iopti_start:self%iopti_end, ibas), &
            y(self%iopti_start:self%iopti_end) /= nodata &
        )

        if (ipos_storage > 0) then
            ridge%x(ipos_storage)%value = tmp
        else
            ridge%y%value = ridge%y%value - tmp * 0.1 &
                / watershed%gw%storage%coefficient%value
        endif

        ! Pumping
        if (allocated(self%inputc%groundwaterpumping%data)) then
            pump_res = watershed%pumping%gw
            call pump_res%set_states_to_zeros()
            allocate(gwpumping(size(self%inputc%groundwaterpumping%data, dim=1)))
            gwpumping = 0.0
            do i = self%sim_opts%istarting_date, self%ntimestep
                call pump_res%pumping_budget( &
                    self%inputc%groundwaterpumping%data(i, ibas), gwpumping(i) &
                )
            enddo
            tmp = pack( &
                gwpumping(self%iopti_start:self%iopti_end), &
                y(self%iopti_start:self%iopti_end) /= nodata &
            )

            if (ipos_pump_coef > 0) then
                ridge%x(ipos_pump_coef)%value = tmp
            else
                ridge%y%value = ridge%y%value - &
                    tmp * watershed%pumping%gw%coefficient%value
            endif
        endif

        ! Influences
        if (self%watershed_tree%tsizes%nmax_infl > 0) then
            do i = 1, self%watershed_tree%tsizes%nmax_infl
                if (allocated(self%inputc%gwinfluence(i)%data)) then
                    pump_res = watershed%influences%gwi(i)
                    call pump_res%set_states_to_zeros()
                    if (allocated(gwpumping)) deallocate(gwpumping)
                    allocate(gwpumping(size(self%inputc%gwinfluence(i)%data, dim=1)))
                    gwpumping = 0.0
                    do j = self%sim_opts%istarting_date, self%ntimestep
                        call pump_res%pumping_budget( &
                            self%inputc%gwinfluence(i)%data(j, ibas), gwpumping(j) &
                        )
                    enddo
                    tmp = pack( &
                        gwpumping(self%iopti_start:self%iopti_end), &
                        y(self%iopti_start:self%iopti_end) /= nodata &
                    )

                    if (ipos_infl_coef(i) > 0) then
                        ridge%x(ipos_infl_coef(i))%value = tmp
                    else
                        ridge%y%value = ridge%y%value - &
                            tmp * watershed%influences%gwi(i)%coefficient%value
                    endif
                endif
            enddo
        endif

        ! Base level
        if (ipos_base_level > 0) then
            ridge%x(ipos_base_level)%value = [(1, i=1, m)]
        else
            ridge%y%value = ridge%y%value - watershed%gw%base_level%value
        endif

        if ((acoef == 0) .and. (ipos_base_level > 0)) then
            ridge%s(ipos_base_level) = sum(ridge%y%value) / size(ridge%y%value)
        else
            call ridge%standardize()

            if (.not. all(ridge%x%std == 0)) then
                ! Not possible if infinite slope
                if (acoef > 1) then
                    ! AX + BX + C or AX + BX
                    call ridge%k_fold_cross_validation(r)
                else if (acoef == 1) then
                    ! AX + B or AX
                    call ridge%quasi_newton_ridge(0., 0., 0, r)
                endif
            endif
            call ridge%destandardize()
        endif

        if (watershed%gw%base_level%opti) then
            watershed%gw%base_level%value = ridge%s(ipos_base_level)
        endif
        if (watershed%gw%storage%opti_regression) then
            watershed%gw%storage%coefficient%value = &
                1. / (1000 * ridge%s(ipos_storage)) * 100
        endif
        if (watershed%pumping%gw%coefficient%opti) then
            watershed%pumping%gw%coefficient%value = ridge%s(ipos_pump_coef)
        endif
        if (self%watershed_tree%tsizes%nmax_infl > 0) then
            do i = 1, self%watershed_tree%tsizes%nmax_infl
                if (watershed%influences%gwi(i)%coefficient%opti) then
                    watershed%influences%gwi(i)%coefficient%value = &
                        ridge%s(ipos_infl_coef(i))
                endif
            enddo
        endif

        end associate
    end subroutine

    subroutine optimize(self, error)
        class(opti_simulation), intent(inout) :: self
        type(toml_error), allocatable, intent(out) :: error

        logical, allocatable :: mask(:)
        integer :: i

        allocate(mask(self%watershed_tree%nwatershed))

        if (self%opt%method == "all") then
            mask = .true.
            call self%update_mask(mask, error)
            if (allocated(error)) return
            call self%rosace_argum_tol_opt(1e-6)
            call self%update_opti()
        else if (self%opt%method == "independent") then
            do i = 1, self%watershed_tree%nwatershed
                mask = .false.
                mask(i) = .true.
                call self%update_mask(mask, error)
                if (allocated(error)) return
                call self%rosace_argum_tol_opt(1e-6)
                call self%update_opti()
            enddo
        else if (self%opt%method == "strahler") then
            do i = 1, maxval(self%watershed_tree%watersheds%strahler_order)
                mask = .false.
                where(self%watershed_tree%watersheds%strahler_order == i)  &
                    mask = .true.
                call self%update_mask(mask, error)
                if (allocated(error)) return
                call self%rosace_argum_tol_opt(1e-6)
                call self%update_opti()
            enddo
        endif

        call self%finalize()

        ! Last run with the latest computed parameters
        call self%init_parameters()
        call self%super_run()
        call self%set_metrics()
        call self%set_opti_metrics()
        call self%set_final_states()
    end subroutine

    subroutine finalize(self)
        class(opti_simulation), intent(inout) :: self

        integer :: i

        associate(bas => self%watershed_tree%watersheds)

        do i = 1, self%watershed_tree%nwatershed
            if (bas(i)%gw%storage%opti_regression) then
                bas(i)%gw%storage%coefficient%opti = .true.
            endif
        enddo

        end associate
    end subroutine

    subroutine rosace_argum_tol_opt(self, tol, no_rota)
        class(opti_simulation), intent(inout) :: self
        real, intent(in) :: tol
        integer, optional, intent(in) :: no_rota

        type(parameter), allocatable :: xpar(:)
        type(parameter), allocatable :: xprim(:)
        type(parameter), allocatable :: xp(:)
        real, allocatable :: c3(:), a3(:), e(:), d(:)
        real, allocatable :: a(:, :), b(:, :), c(:, :), v(:, :)
        real :: f0, f1, df, de, dd, a1, a2, a4, a5, alfa, alfa1, alfa2, alfa3, b1, b2, c1, c2
        integer :: indo, i, k, lh, j, l, j1, j2, j3, k1, n1, iexit, iexis_rotat, i_reinit
        integer :: no_rotation
        integer :: n

        allocate(xpar(self%n))
        allocate(xprim(self%n))
        allocate(xp(self%n))
        allocate(c3(self%n))
        allocate(a3(self%n))
        allocate(e(self%n))
        allocate(d(self%n))
        allocate(a(self%n, self%n))
        allocate(b(self%n, self%n))
        allocate(c(self%n, self%n))
        allocate(v(self%n, self%n))

        if (self%n == 0) then
            return
        endif

        n = self%n

        if (present(no_rota)) then
            no_rotation = no_rota
        else
            no_rotation = 0
        endif

        indo = 0
        k = 0
        lh = 0
        iexis_rotat = 0
        i_reinit = 1
        ! Itération Zéro : K = 0
        call self%foptim(xpar, k, f1, xprim)
        j = 0
        xpar = xprim
        f0 = f1
        df = 0.
        if (k >= self%opt%maxit) return
        ! Matrice Identité
        v(:, :) = 0.
        do j = 1, n
            v(j, j) = 1.
        enddo
        i_reinit = 1
        bal_nouv_cycle: do while (.true.)
            ! Début des itérations pour une orientation v(i, j)
            ! La matrice v(i,j) contient l'orientation des axes de recherche
            ! (indice j) par rapport aux axes des paramètres (indice i)
            ! e() = "Pas" pour l'exploration
            if (i_reinit == 1) then
                i_reinit = 0
                e = 0.1
                a3 = 2.
                d = 0.
            endif
            j = 1
            bal_axe_j: do while (.true.)
                ! Boucle sur J : Axe de recherche
                k = k + 1
                do l = 1, n
                    xp(l) = xpar(l)
                    xpar(l)%value = xpar(l)%value + e(j) * v(l,j)
                    ! Limitation des paramètres par les bornes
                    xpar(l)%value = min(max(xpar(l)%value, xpar(l)%lower), xpar(l)%upper )
                enddo
                ! Itération suivante
                call self%foptim(xpar, k, f1, xprim)

                lh = 0
                ! Test si les bornes sont atteintes => LH = 1
                do l = 1, n
                    if (abs(v(l, j)) <= (tol*tol)) cycle
                    if ( (abs(xprim(l)%value - xprim(l)%lower) <= tol).or. &
                         (abs(xprim(l)%value - xprim(l)%lower) <= tol * abs(xprim(l)%lower)).or. &
                         (abs(xprim(l)%value - xprim(l)%upper) <= tol).or. &
                         (abs(xprim(l)%value - xprim(l)%upper) <= tol * abs(xprim(l)%upper)) ) lh = 1
                enddo
                if (f1 > (f0 + tol)) then
                    ! Échec franc : Détérioration de plus de TOL
                    df = f1 - f0
                    ! On reprend les paramètres précedents et pour l'exploration -1/2 pas
                    xpar = xp
                    e(j) = -0.5 * e(j)
                    if (a3(j) < 1.5) a3(j) = 0.
                else
                    ! Le critère F1 est inférieur au précédent + TOL
                    ! *** C-à-d << meilleur >>  ou  << Dégradé de moins de TOL >> ***
                    ! => Amélioration : On continue dans cette voie
                    ! Repérage des paramètres conduisant à modifier le pas de recherche sur l'axe J
                    de = e(j)
                    iexit = 0
                    do l = 1, n
                        if (abs(v(l, j)) <= tol) cycle
                        dd = (xprim(l)%value - xp(l)%value) / v(l, j)
                        if (abs(dd) <= 1.e-3) then
                            ! Modification du pas de recherche e(J)
                            ! si les écarts observés sont insuffisants
                            ! Si on a atteint les bornes :
                            ! => On choisit le pas de recherche E(J) pour s'en écarter
                            ! On repart avec un incrément égal à 0.1
                            e(j) = sign(0.1 , e(j))
                            if (xprim(l)%value >= xprim(l)%upper) e(j) = -sign(0.1 , v(l,j))
                            if (xprim(l)%value <= xprim(l)%lower) e(j) =  sign(0.1 , v(l,j))
                            iexit = 1
                            exit
                        endif
                        if ((de / dd) >= 1.) de = dd
                    enddo
                    ! Modification du pas de recherche E(J) si les écarts observés sont
                    ! suffisants pour être pris en compte
                    if (iexit == 0) then
                        e(j) = de
                        d(j) = d(j) + e(j)
                        e(j) = 3. * e(j)
                    endif
                    ! Modification des paramètres
                    ! (Ici donc uniquement si Gain)
                    xpar = xprim
                    df = f0 - f1
                    if (lh /= 1) then
                        ! Ici : On ne touche pas une Borne
                        if (abs(df) < tol*tol) then
                            ! Le gain est strictement nul numériquement
                            ! => On ne modifie ni le paramètre, ni le pas => Stagne.
                            ! (On a peut être un effet de seuil)
                            ! (On avait multiplié E par 3 => On le redivise)
                            e(j) = e(j) / 3.
                            xpar = xp
                        endif
                    endif
                    ! On actualise F0 = Meilleur critère rencontré
                    f0 = f1
                    a3(j) = 1.
                endif
                if (k >= self%opt%maxit) return
                ! Instructions rajoutées pour pouvoir continuer à explorer les axes suivant un échec
                ! même quand ils ont fourni des échecs aux itérations précédentes
                if (j < n) then
                    j = j + 1
                    cycle bal_axe_j
                endif
                do j3 = 1, n
                    if (a3(j3) >= 0.5) then
                        i_reinit = 0
                        cycle bal_nouv_cycle
                    endif
                enddo
                ! Si 2 variables : Pas de rotation sinon l'algorithme est incorrect : Fait appel à K1 = 3 !
                ! Pas de rotation d'axes si : NO_ROTATION >= 1
                if ((n == 2).or.(no_rotation >= 1)) then
                    i_reinit = 0
                    cycle bal_nouv_cycle
                endif
                ! Rotation des axes
                a2 = 0.
                ! Modif D.TH 12/7/1983 : Si N = 1 => Ne pas augmenter J (direct Cycle BAL_AXE_J)
                ! 12/10/1990 : Si N = 2  => Pas de rotation non plus
                if (n < 2) cycle bal_axe_j
                exit
            enddo bal_axe_j
            iexis_rotat = 1
            k1 = 1
            n1 = 1
            ! Lignes rajoutées pour éviter le blocage quand une rotation intervient
            ! sans qu'aucun axe n'ait fourni de succès conduisant à un déplacement
            ! => On repart alors dans le repère initial.
            ! L'indice INDO évite de le faire 2 fois de suite
            iexit = 0
            do j = 1, n
                if (d(j) /= 0.) then
                    ! Au moins un paramètre a varié significativement
                    iexit = 1
                    exit
                endif
            enddo
            select case (iexit)
            case (0)
                indo = indo + 1
                if (indo == 2) then
                    return
                endif
                d(1:n) = 0.1
                ! Matrice Identité
                v(1:n, 1:n) = 0.
                do j = 1, n
                    v(j, j) = 1.
                enddo
                i_reinit = 1
                cycle bal_nouv_cycle
            case (1)
                do while (.true.)
                    if (indo == 1) indo = 0
                    do i = 1, n
                        do j = n1, n
                            a1 = d(j) * v(i,j)
                            a2 = a2 + a1
                        enddo
                        a(i, k1) = a2
                        a2 = 0.
                    enddo
                    k1 = k1 + 1
                    if (k1 > n) exit
                    n1 = n1 + 1
                    cycle
                enddo
                k1 = 1
                do while (.true.)
                    a4 = 0.
                    do i=1,n
                        a5 = a(i,k1) * a(i,k1)
                        a4 = a4 + a5
                    enddo
                    a4 = sqrt(a4)
                    select case (n)
                    case (2:)
                        select case (k1)
                        case (:1)
                            alfa1 = a4
                            k1 = k1 + 1
                            cycle
                        case (2)
                            alfa2 = a4
                            k1 = k1 + 1
                            cycle
                        case (3:)
                            alfa3 = a4
                            if (abs(alfa3) <= 1.e-10) alfa3 = sign(1. , alfa3)
                            alfa = alfa2 / alfa3
                            if (abs(alfa) >= 9999.) alfa = sign(9999. , alfa)
                        end select
                    end select
                    exit
                enddo
                j = 1
                b(1:n, j) = a(1:n, j)
                b2 = 0.
                do i=1,n
                    b1 = b(i, j) ** 2.
                    b2 = b2 + b1
                enddo
                ! Lignes rajoutées pour éviter les indéterminations
                ! pour les cas ou  aucun déplacement n'est significatif
                if (abs(b2) <= 1.e-7) then
                    v(1:n, j) = 0.
                    v(j, j) = 1.
                else
                    b2 = sqrt(b2)
                    v(1:n, j) = b(1:n, j) / b2
                endif
                c2 = 0.
                b2 = 0.
                if (n >= 2) then
                    ! Uniquement si au moins 2 paramètres
                    do j = 2, n
                        j2 = j - 1
                        do j1 = 1, j2
                            do i = 1, n
                                c1 = a(i, j) * v(i, j1)
                                c2 = c2 + c1
                            enddo
                            c3(j1) = c2
                            c2 = 0.
                        enddo
                        do j1 = 1, j2
                            c(1:n, j1) = c3(j1) * v(1:n, j1)
                        enddo
                        c(1:n, j) = 0.
                        do i = 1, n
                            do j1 = 1, j2
                                c(i, j) = c(i, j) + c(i, j1)
                            enddo
                        enddo
                        b(1:n, j) = a(1:n, j) - c(1:n, j)
                        do i = 1, n
                            b1 = b(i, j) ** 2
                            b2 = b2 + b1
                        enddo
                        ! Lignes rajoutées pour éviter les indéterminations
                        ! pour les directions n'ayant donné aucun déplacement
                        if (b2 < 1.e-10) then
                            b2 = 0.
                            do i = 1, n
                                b(i, j) = -c(i, j)
                                if (i == j) b(i, j) = 1. + b(i, j)
                                b1 = b(i, j) * b(i, j)
                                b2 = b2 + b1
                            enddo
                        endif
                        b2 = sqrt(b2)
                        v(1:n, j) = b(1:n, j) / b2
                        c2 = 0.
                        b2 = 0.
                    enddo
                endif
                i_reinit = 1
                cycle bal_nouv_cycle
            end select
            exit bal_nouv_cycle
        enddo bal_nouv_cycle
    end subroutine

    subroutine write_opti_simulation_outputs(self, dir)
        class(opti_simulation), intent(inout) :: self
        character(len=*), intent(in) :: dir

        character(len=:), allocatable :: name

        name = trim(dir)//'/metrics_optimization_watertable.csv'
        call write_metrics( &
            name, self%outputc%metrics_opti_gw, self%watershed_tree &
        )
        name = trim(dir)//'/metrics_optimization_riverflow.csv'
        call write_metrics( &
            name, self%outputc%metrics_opti_river, self%watershed_tree &
        )
    end subroutine

end module mod_opti_simulation