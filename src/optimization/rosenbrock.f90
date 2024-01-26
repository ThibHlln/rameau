module mod_rosenbrock
    use iso_fortran_env, only: stdout => output_unit
    use kind_parameter, only: i8
    use mod_optimization_settings
    use mod_opti_simulation
    use mod_parameter
    use mod_metrics, only : nse, kge, kge_2012
    use mod_input
    use mod_output
    use mod_common_record
    use mod_ridge_regression
    use mod_states_collection
    use mod_my_date

    implicit none

    real, private :: f1_prec

    type(parameter), private, allocatable :: param(:)
    integer, private, allocatable :: param_id_watershed(:, :)

    logical, private, allocatable :: param_opti_save(:)
    logical, private, allocatable :: param_reg_opti_save(:)

    integer, private, allocatable :: mask_index_watershed(:)

    abstract interface
        function objective_function(obs, sim, abs) result(value)
            real, intent(in) :: obs(:, :)
            real, intent(in) :: sim(:, :)
            integer, intent(in) :: abs
            real, allocatable :: value(:)
        end function
    end interface

    type, public :: rosenbrock
        type(opti_simulation) :: sim
        integer :: n
        integer :: iopti_start
        integer :: iopti_end
        type(input) :: riverobs
        type(optimization_settings) :: opt
        type(states_collection) :: init_statesc
        logical, allocatable :: mask_watershed(:)
    contains
        procedure :: init => init_rosen
        procedure :: finalize => finalize_rosen
        procedure :: update_mask
        procedure :: rosace_argum_tol_opt
        procedure :: update_opti
        procedure, private :: foptim
        procedure, private :: check_opti_obs
        procedure, private :: check_opti_date
        procedure, private :: check_groundwater_sameas
        procedure, private :: regressions
        procedure, private :: correlation_watertable
        procedure, private :: correlation_riverflow
        procedure, private :: get_objective
        procedure, private :: get_param
        procedure, private :: set_param
        procedure, private :: threshold_effect
        procedure, private :: set_param_sameas_values
        procedure, private :: set_param_id_watershed
    end type

contains

    subroutine init_rosen(self, sim, init_statesc, opt, error)
        class(rosenbrock), intent(inout) :: self
        type(opti_simulation), intent(in) :: sim
        type(states_collection), intent(in) :: init_statesc
        type(optimization_settings), intent(in) :: opt
        type(error_type), allocatable, intent(out) :: error

        real :: dt
        integer :: i, j
        integer, allocatable :: npara(:)
        integer :: n

        f1_prec = +1e+10

        self%sim = sim
        self%opt = opt
        self%init_statesc = init_statesc

        self%iopti_start = sim%sim_opts%istarting_date
        self%iopti_end = size(sim%inputc%rainfall%dates)


        associate(bas => self%sim%watershed_tree%watersheds)

        do i = 1, self%sim%watershed_tree%nwatershed
            if(bas(i)%gw%storage%regression .and. (bas(i)%gw%storage%coefficient%opti)) then
                bas(i)%gw%storage%opti_regression = .true.
                bas(i)%gw%storage%coefficient%opti = .false.
            endif
        enddo

        ! Number of parameters for all watersheds except for confluence
        n = self%sim%watershed_tree%nwatershed- self%sim%watershed_tree%nconfl
        allocate(npara(n))
        do i = 1, n
            npara(i) = 23
            do j = 1, size(bas(i)%gw%res)
                npara(i) = npara(i) + 5
            enddo
        enddo

        ! Allocations
        if (allocated(param)) deallocate(param)
        allocate(param(sum(npara)))
        if (allocated(param_id_watershed)) deallocate(param_id_watershed)
        allocate(param_id_watershed(size(param), 2))

        if (allocated(param_opti_save)) deallocate(param_opti_save)
        allocate(param_opti_save(size(param)))
        if (allocated(param_reg_opti_save)) deallocate(param_reg_opti_save)
        allocate(param_reg_opti_save(self%sim%watershed_tree%nwatershed * 6))

        if (allocated(self%mask_watershed)) deallocate(self%mask_watershed)
        allocate(self%mask_watershed(self%sim%watershed_tree%nwatershed))

        ! Initialization for all watersheds
        self%mask_watershed = .true.

        ! Check consitence of sameas option for groundwater reservoirs
        do i = 1, self%sim%watershed_tree%nwatershed
            do j = 1, size(bas(i)%gw%res)
                call self%check_groundwater_sameas(bas(i)%gw%res(j)%exchanges, j, error)
                if (allocated(error)) return
                call self%check_groundwater_sameas(bas(i)%gw%res(j)%halflife%tdrain, j, error)
                if (allocated(error)) return
                call self%check_groundwater_sameas(bas(i)%gw%res(j)%halflife%tbaseflow, j, error)
                if (allocated(error)) return
                call self%check_groundwater_sameas(bas(i)%gw%res(j)%overflow%halflife%time, j, error)
                if (allocated(error)) return
                call self%check_groundwater_sameas(bas(i)%gw%res(j)%overflow%threshold, j, error)
                if (allocated(error)) return
            enddo
        enddo

        param(:) = parameter()
        ! Transfer parameters from simulation to param(:)
        call self%get_param()
        ! Adjust opti according to sameas and adjust values 
        ! according to lower and upper bounds for param(:)
        call set_param_opti_and_bounds()

        ! Save optimization flags before defining id_watershed
        param_opti_save(:) = param(:)%opti

        do i = 1, self%sim%watershed_tree%nwatershed
            param_reg_opti_save((i - 1) * 6 + 1) = bas(i)%gw%base_level%opti
            param_reg_opti_save((i - 1) * 6 + 2) = bas(i)%gw%storage%opti_regression
            param_reg_opti_save((i - 1) * 6 + 3) = bas(i)%river%area%opti
            param_reg_opti_save((i - 1) * 6 + 4) = bas(i)%river%minimum_riverflow%opti
            param_reg_opti_save((i - 1) * 6 + 5) = bas(i)%pumping%gw%coefficient%opti
            param_reg_opti_save((i - 1) * 6 + 6) = bas(i)%pumping%river%coefficient%opti
        enddo

        ! Define param_id_watershed (id_watershed, indice of npara)
        ! It does not change for the rest of the simulation
        call self%set_param_id_watershed(npara)

        ! Equalize values according to sameas for param(:)
        call self%set_param_sameas_values()

        ! Check data
        if ((.not.allocated(self%sim%inputc%groundwaterobs%data)) .and. &
            (.not. allocated(self%sim%inputc%riverobs%data))) then
            call fatal_error(error, "Observations needed for optimization.")
            return
        endif

        if (any(bas(:)%river%weight /= 0.) .and. &
            (.not. allocated(self%sim%inputc%riverobs%data))) then
            call fatal_error(error, "River observations needed for optimization.")
            return
        endif

        if (any(bas(:)%gw%weight /= 0.) .and. &
            (.not. allocated(self%sim%inputc%groundwaterobs%data))) then
            call fatal_error(error, "Groundwater observations needed for optimization.")
            return
        endif

        if (any(bas(:)%river%area%opti)) then
            dt = real(sim%deltat(1))
            if (.not. all(sim%deltat == dt)) then
                call fatal_error(error, ("Area optimization through regression &
                                   & not allowed with variable timesteps"))
                return
            endif
        endif

        call self%check_opti_date(opt%starting_date%date_sec, self%iopti_start)
        if (self%iopti_start < 0) then
            self%iopti_start = self%sim%sim_opts%istarting_date
        else if (self%iopti_start < self%sim%sim_opts%istarting_date) then
            call fatal_error(error, &
                'Optimization starting date older than simulation starting date' &
            )
            return
        else if (self%iopti_start == 0) then
            call fatal_error(error, &
                'Optimization starting date not included in time steps.' &
            )
            return
        endif
        call self%opt%starting_date%init( &
            self%sim%inputc%rainfall%dates(self%iopti_start)%date &
        )

        call self%check_opti_date(opt%ending_date%date_sec, self%iopti_end)
        if (self%iopti_end < 0) then
            self%iopti_end = self%sim%ntimestep
        else if (self%iopti_end < self%iopti_start) then
            call fatal_error(error, &
                'Optimization ending date older than optimization starting date' &
            )
            return
        else if (self%iopti_end == 0) then
            call fatal_error(error, &
                'Optimization ending date not included in time steps.' &
            )
            return
        endif
        call self%opt%ending_date%init( &
            self%sim%inputc%rainfall%dates(self%iopti_end)%date &
        )

        ! Transformation of riverobs
        if (allocated(self%sim%inputc%riverobs%data)) then
            self%riverobs = self%sim%inputc%riverobs
            call self%riverobs%transform(opt%transformation)
        endif

        end associate
    end subroutine

    subroutine set_param_id_watershed(self, npara)
        class(rosenbrock), intent(inout) :: self
        integer, intent(in) :: npara(:)

        integer :: i, k
        integer :: ibas
        integer :: start
        integer :: end

        param_id_watershed(:, :) = 0
        start = 1
        end = 0
        i = 1
        do ibas = 1, self%sim%watershed_tree%nwatershed
            if (.not. self%sim%watershed_tree%watersheds(ibas)%is_confluence) then
                if (i >= 2) then
                    start = start + npara(i-1)
                endif
                end = end + npara(i)
                param_id_watershed(start:end, 1) = self%sim%watershed_tree%watersheds(ibas)%id_watershed
                param_id_watershed(start:end, 2) = [(k, k = 1, npara(i))]
                i = i + 1
            endif
        enddo
    end subroutine

    subroutine check_groundwater_sameas(self, par, ires, error)
        class(rosenbrock), intent(inout) :: self
        type(parameter), intent(in) :: par
        integer, intent(in) :: ires
        type(error_type), allocatable, intent(out) :: error

        integer :: i
        integer :: id

        id = par%sameas
        if (id /= 0) then
            do i = 1, self%sim%watershed_tree%nwatershed
                if (self%sim%watershed_tree%watersheds(i)%id_watershed == id) then
                    if (ires > size(self%sim%watershed_tree%watersheds(i)%gw%res)) then
                        call fatal_error( &
                            error, &
                            "Error in sameas option for groundwater" &
                        )
                        return
                    endif
                endif
            enddo
        endif
    end subroutine

    subroutine finalize_rosen(self, sim)
        class(rosenbrock), intent(inout) :: self
        type(opti_simulation), intent(inout) :: sim

        integer :: i

        associate(bas => self%sim%watershed_tree%watersheds)

        do i = 1, self%sim%watershed_tree%nwatershed
            if (bas(i)%gw%storage%opti_regression) then
                bas(i)%gw%storage%coefficient%opti = .true.
            endif
        enddo

        sim%watershed_tree%watersheds(:) = self%sim%watershed_tree%watersheds(:)

        end associate
    end subroutine

    subroutine check_opti_date(self, date, iopti)
        class(rosenbrock), intent(inout) :: self
        integer(i8), intent(in) :: date
        integer, intent(out) :: iopti

        integer :: iopti_gw = 0
        integer :: iopti_river = 0

        integer(i8) :: ii

        iopti = -1

        if (date /= huge(ii)) then
            if (allocated(self%sim%inputc%riverobs%dates)) then
                iopti_river = findloc( &
                    self%sim%inputc%riverobs%dates%date_sec, date, dim=1 &
                )
            endif

            if (allocated(self%sim%inputc%groundwaterobs%dates)) then
                iopti_gw = findloc( &
                    self%sim%inputc%groundwaterobs%dates%date_sec, &
                    date, dim=1 &
                )
            endif

            iopti = max(iopti_river, iopti_gw)
        endif
    end subroutine

    subroutine update_mask(self, mask, error)
        class(rosenbrock), intent(inout) :: self
        logical, intent(inout) :: mask(:)
        type(error_type), allocatable, intent(out) :: error

        integer :: i, j
        integer :: id_bas

        ! Filter by selected watersheds to optimize
        if (allocated(self%opt%selected_watersheds)) then
            do i = 1, self%sim%watershed_tree%nwatershed
                if (mask(i) .and. (all(self%opt%selected_watersheds /= &
                        self%sim%watershed_tree%watersheds(i)%id_watershed))) then
                    mask(i) = .false.
                endif
            enddo
        endif

        ! Set index of mask_watershed
        if (allocated(mask_index_watershed)) deallocate(mask_index_watershed)
        allocate(mask_index_watershed(count(mask)))

        if (size(mask_index_watershed, dim=1) == 0) then
            call fatal_error(error, &
                'No watersheds to optimize.' &
            )
            return
        endif

        j = 1
        do i = 1, self%sim%watershed_tree%nwatershed
            if (mask(i)) then
                mask_index_watershed(j) = i
                j = j + 1
            endif
        enddo

        call self%check_opti_obs(error)
        if (allocated(error)) return

        ! Set opti to false if mask_watershed is false.
        do i = 1, self%sim%watershed_tree%nwatershed
            if (.not. mask(i)) then
                id_bas = self%sim%watershed_tree%watersheds(i)%id_watershed
                where(param_id_watershed(:, 1) == id_bas) param%opti = .false.
                self%sim%watershed_tree%watersheds(i)%gw%base_level%opti = .false.
                self%sim%watershed_tree%watersheds(i)%gw%storage%opti_regression = .false.
                self%sim%watershed_tree%watersheds(i)%river%area%opti = .false.
                self%sim%watershed_tree%watersheds(i)%river%minimum_riverflow%opti = .false.
                self%sim%watershed_tree%watersheds(i)%pumping%gw%coefficient%opti = .false.
                self%sim%watershed_tree%watersheds(i)%pumping%river%coefficient%opti = .false.
            endif
        enddo

        self%n = count(param%opti)
        if (self%n == 0) then
            call fatal_error(error, &
                'No parameters to optimize.' &
            )
            return
        endif

        ! Transfer parameters from param(:) to simulation
        call self%set_param()

        self%mask_watershed = mask
    end subroutine

    subroutine update_opti(self)
        class(rosenbrock), intent(inout) :: self

        integer :: i
        integer :: nreg = 6

        self%mask_watershed = .true.

        call self%get_param()

        param%opti = param_opti_save

        associate(bas => self%sim%watershed_tree%watersheds)

        do i = 1, self%sim%watershed_tree%nwatershed
            bas(i)%gw%base_level%opti = param_reg_opti_save((i - 1) * nreg + 1)
            bas(i)%gw%storage%opti_regression = param_reg_opti_save((i - 1) * nreg + 2)
            bas(i)%river%area%opti = param_reg_opti_save((i - 1) * nreg + 3)
            bas(i)%river%minimum_riverflow%opti = param_reg_opti_save((i - 1) * nreg + 4)
            bas(i)%pumping%gw%coefficient%opti = param_reg_opti_save((i - 1) * nreg + 5)
            bas(i)%pumping%river%coefficient%opti = param_reg_opti_save((i - 1) * nreg + 6)
        enddo

        call self%set_param()

        end associate
    end subroutine

    subroutine set_param_opti_and_bounds()
        where(param(:)%sameas /= 0) param(:)%opti = .false.
        where(param(:)%opti)
            where(param(:)%value < param(:)%lower) &
                param(:)%value = param(:)%lower + 1e-4
            where(param(:)%value > param(:)%upper) &
                param(:)%value = param(:)%upper - 1e-4
        end where
    end subroutine

    subroutine set_param_sameas_values(self)
        class(rosenbrock), intent(inout) :: self

        integer :: i, j
        integer :: id_bas, id_par
        integer :: iloc
        logical, allocatable :: mask(:)

        allocate(mask(size(param)))

        do i = 1, self%sim%watershed_tree%nwatershed
            if (.not. self%sim%watershed_tree%watersheds(i)%is_confluence) then
                id_bas = self%sim%watershed_tree%watersheds(i)%id_watershed
                do j = 1, size(param)
                    if (param(j)%sameas == id_bas) then
                        id_par = param_id_watershed(j, 2)
                        ! Look fo the indice iloc in param that corresponds
                        ! to (id_bas, id_par)
                        mask = .false.
                        where((param_id_watershed(:, 1) == id_bas) .and. &
                            (param_id_watershed(:, 2) == id_par)) mask = .true.
                        iloc = findloc(mask, .true., dim=1)
                        ! iloc could be equal to j if parameter of watershed sameas itself
                        if ((iloc > 0) .and. (iloc /= j)) then
                            param(j)%value = param(iloc)%value
                        endif
                    endif
                enddo
            endif
        enddo
    end subroutine

    subroutine check_opti_obs(self, error)
        class(rosenbrock), intent(inout) :: self
        type(error_type), allocatable, intent(out) :: error

        integer :: i
        character(len=:), allocatable :: message
        character(len=1000) :: yywatershed
        logical :: skip

        skip = .false.

        associate(bas => self%sim%watershed_tree%watersheds)

        if (all(bas(mask_index_watershed(:))%river%weight == 0.) .and. &
            all(bas(mask_index_watershed(:))%gw%weight == 0.)) then
            message = "All weights are equal to zero for optimization of watersheds:"
            do i = 1, size(mask_index_watershed)
                write(yywatershed, '(X, I0)') mask_index_watershed(i)
                message = message // trim(yywatershed)
            enddo
            call fatal_error(error, trim(message))
            return
        endif

        associate(robs => self%sim%inputc%riverobs, &
            gwobs => self%sim%inputc%groundwaterobs)
        do i = 1, size(mask_index_watershed)
            if (bas(mask_index_watershed(i))%river%weight /= 0.) then
                if (all(robs%data( &
                        self%iopti_start:self%iopti_end, mask_index_watershed(i) &
                    ) == robs%nodata)) then
                    skip = .true.
                    exit
                endif
            endif
            if (bas(mask_index_watershed(i))%gw%weight /= 0.) then
                if (all(gwobs%data( &
                    self%iopti_start:self%iopti_end, mask_index_watershed(i) &
                ) == gwobs%nodata)) then
                    skip = .true.
                    exit
                endif
            endif
        enddo
        end associate

        if (skip) then
            message = 'No observations available for optimization of watershed :'
            write(yywatershed, '(X, I0)') mask_index_watershed(i)
            message = message // trim(yywatershed)
            call fatal_error(error, trim(message))
            return
        endif

        end associate
    end subroutine

    subroutine regressions(self)
        class(rosenbrock), intent(inout) :: self

        integer :: i, j
        logical, allocatable :: done(:)

        allocate(done(self%sim%watershed_tree%nwatershed))

        done(:) = .false.

        if (allocated(self%sim%inputc%groundwaterobs%data)) then
            do i = 1, self%sim%watershed_tree%nwatershed
                call self%correlation_watertable( &
                    i, &
                    self%sim%inputc%groundwaterobs%data(:, i), &
                    self%sim%inputc%groundwaterobs%nodata &
                )
            enddo

            call self%sim%watertable_simulation()
        endif

        associate(watersheds => self%sim%watershed_tree%watersheds, &
            oc => self%sim%outputc)

        self%sim%rdelay(:, :) = 0.0
        do i = 1, maxval(watersheds%strahler_order)
            self%sim%mask(:) = .false.
            where(watersheds(:)%strahler_order == i) self%sim%mask(:) = .true.
            do while (any(self%sim%mask))
                do j = 1, self%sim%watershed_tree%nwatershed
                    if (self%sim%mask(j)) then
                        if (watersheds(j)%is_source) then
                            call self%correlation_riverflow( &
                                j, self%sim%inputc%riverobs%data(:, j), &
                                self%sim%inputc%riverobs%nodata &
                            )
                            call self%sim%riverflow_sum(j)
                            self%sim%mask(j) = .false.
                            done(j) = .true.
                        else if (.not. all(self%sim%mask(watersheds(j)%iupstream))) then
                            if (all(done(watersheds(j)%iupstream))) then
                                self%sim%rdelay(:, 1:size(watersheds(j)%iupstream)) = &
                                    self%sim%delayed_data(j)
                                self%sim%delayed_riverflow(:) = &
                                    sum(self%sim%rdelay(:, 1:size(watersheds(j)%iupstream)), dim=2)
                                call self%correlation_riverflow( &
                                    j, &
                                    self%sim%inputc%riverobs%data(:, j) - self%sim%delayed_riverflow(:), &
                                    self%sim%inputc%riverobs%nodata &
                                )
                                call self%sim%riverflow_sum(j)
                                oc%riverflow%data(:, j) = oc%riverflow%data(:, j) + &
                                    self%sim%delayed_riverflow(:)
                                self%sim%mask(j) = .false.
                                done(j) = .true.
                            endif
                        endif
                    endif
                enddo
            enddo
        enddo

        end associate
    end subroutine

    subroutine correlation_riverflow(self, ibas, y, nodata)
        class(rosenbrock), intent(inout) :: self
        integer, intent(in) :: ibas
        real, intent(in) :: y(:)
        integer, intent(in) :: nodata

        type(ridge_regression) :: ridge
        real, allocatable :: tmp(:)
        integer :: n, m
        integer :: i
        integer :: ipos_area = 0
        integer :: ipos_pump_coef = 0
        integer :: ipos_min_flow = 0
        real :: r
        
        associate( &
            watersheds => self%sim%watershed_tree%watersheds, &
            dt => self%sim%deltat(:), &
            oc => self%sim%outputc &
        )

        n = 0

        if (watersheds(ibas)%river%area%opti) then
            n = n + 1
            ipos_area = n
        endif
        if (watersheds(ibas)%pumping%river%coefficient%opti) then
            n = n + 1
            ipos_pump_coef = n
        endif
        if (watersheds(ibas)%river%minimum_riverflow%opti) then
            n = n + 1
            ipos_min_flow = n
            if (n == 1) then
                n = n + 1
                ipos_area = n
            endif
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

        tmp(:) = pack( &
                oc%riverflow_local%data( &
                    self%iopti_start:self%iopti_end,  &
                    ibas &
                ), &
                y(self%iopti_start:self%iopti_end) /= nodata &
            )
        if (ipos_area > 0) then
            ridge%x(ipos_area)%value = tmp
        else
            ! If no area optimization, remove the contribution
            ridge%y%value(:) = ridge%y%value(:) - &
                watersheds(ibas)%river%area%value * 1e+3 * tmp(:) / real(dt(1)) ! mm/dt => m3/s and km2 => m2
        endif

        if (allocated(self%sim%riverpumping%data)) then
            tmp(:) = pack( &
                    self%sim%riverpumping%data( &
                        self%iopti_start:self%iopti_end, &
                        ibas &
                    ), &
                    y(self%iopti_start:self%iopti_end) /= nodata &
                )
            if (ipos_pump_coef > 0) then
                ridge%x(ipos_pump_coef)%value = tmp(:)
            else
            ! If no coefficient optimization, remove the contribution
                ridge%y%value(:) = ridge%y%value(:) - watersheds(ibas)%pumping%river%coefficient%value * tmp(:)
            endif
        endif

        if (ipos_min_flow > 0) then
            ridge%x(ipos_min_flow)%value = [(1, i=1, m)]
        endif

        call ridge%standardize()

        if (.not. all(ridge%x%std == 0)) then
            ! Not possible if infinite slope
            if (((ipos_min_flow> 0) .and. n > 2)) then
                call ridge%k_fold_cross_validation(r)
            else if (n > 1) then
                call ridge%k_fold_cross_validation(r)
            else
                call ridge%quasi_newton_ridge(0., 0., 0, r)
            endif
            call ridge%destandardize()

            if (watersheds(ibas)%river%area%opti) then
                watersheds(ibas)%river%area%value = ridge%s(ipos_area)  * 1e-3 * real(dt(1)) ! m3/mm to km2
            endif
            if (watersheds(ibas)%river%minimum_riverflow%opti) then
                watersheds(ibas)%river%minimum_riverflow%value = max(ridge%s(ipos_min_flow), 0.)
            endif
            if (watersheds(ibas)%pumping%river%coefficient%opti) then
                watersheds(ibas)%pumping%river%coefficient%value = ridge%s(ipos_pump_coef)
            endif
        endif

        end associate
    end subroutine

    subroutine correlation_watertable(self, ibas, y, nodata)
        class(rosenbrock), intent(inout) :: self
        integer, intent(in) :: ibas
        real, intent(in) :: y(:)
        integer, intent(in) :: nodata

        type(ridge_regression) :: ridge
        real, allocatable :: tmp(:)
        integer :: n, m
        integer :: i
        integer :: ipos_storage
        integer :: ipos_base_level
        integer :: ipos_pump_coef
        real :: r

        ipos_storage = 0
        ipos_base_level = 0
        ipos_pump_coef = 0

        associate(watersheds => self%sim%watershed_tree%watersheds, &
            nres => self%sim%watershed_tree%watersheds(ibas)%gw%observed_reservoir, &
            oc => self%sim%outputc)

        n = 0

        if (watersheds(ibas)%gw%storage%opti_regression) then
            n = n + 1
            ipos_storage = n
        endif
        if (watersheds(ibas)%pumping%gw%coefficient%opti) then
            n = n + 1
            ipos_pump_coef = n
        endif
        if (watersheds(ibas)%gw%base_level%opti) then
            n = n + 1
            ipos_base_level = n
            if (n == 1) then
                n = n + 1
                ipos_storage = n
            endif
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

        ridge%y%value = pack(y(self%iopti_start:self%iopti_end), &
            y(self%iopti_start:self%iopti_end) /= nodata)

        tmp = pack( &
            oc%gw_state(nres)%data( &
                self%iopti_start:self%iopti_end, ibas &
            ), &
            y(self%iopti_start:self%iopti_end) /= nodata &
        )

        if (ipos_storage > 0) then
            ridge%x(ipos_storage)%value = tmp
        else
            ridge%y%value = ridge%y%value - tmp * 0.1 &
                / watersheds(ibas)%gw%storage%coefficient%value
        endif

        if (allocated(self%sim%groundwaterpumping%data)) then
            tmp = pack( &
                self%sim%groundwaterpumping%data( &
                    self%iopti_start:self%iopti_end, ibas &
                ), &
                y(self%iopti_start:self%iopti_end) /= nodata &
            )

            if (ipos_pump_coef > 0) then
                ridge%x(ipos_pump_coef)%value = tmp
            else
                ridge%y%value = ridge%y%value - &
                    watersheds(ibas)%gw%base_level%value
            endif
        endif

        if (ipos_base_level > 0) then
            ridge%x(ipos_base_level)%value = [(1, i=1, m)]
        else
            ridge%y%value = ridge%y%value - watersheds(ibas)%gw%base_level%value
        endif

        call ridge%standardize()

        if (.not. all(ridge%x%std == 0)) then
            ! Not possible if infinite slope
            if (((ipos_base_level > 0) .and. n > 2)) then
                call ridge%k_fold_cross_validation(r)
            else if (n > 1) then
                call ridge%k_fold_cross_validation(r)
            else
                call ridge%quasi_newton_ridge(0., 0., 0, r)
            endif
            call ridge%destandardize()

            if (watersheds(ibas)%gw%base_level%opti) then
                watersheds(ibas)%gw%base_level%value = ridge%s(ipos_base_level)
            endif
            if (watersheds(ibas)%gw%storage%opti_regression) then
                watersheds(ibas)%gw%storage%coefficient%value = 1. / (1000 * ridge%s(ipos_storage)) * 100
            endif
            if (watersheds(ibas)%pumping%gw%coefficient%opti) then
                watersheds(ibas)%pumping%gw%coefficient%value = ridge%s(ipos_pump_coef)
            endif
        endif

        end associate
    end subroutine

    subroutine set_param(self)
        class(rosenbrock), intent(inout) :: self

        integer :: i, k
        integer :: nres
        integer :: itmp

        associate(bas => self%sim%watershed_tree%watersheds)

        itmp = 0
        do i = 1, size(bas)
            nres = size(self%sim%watershed_tree%watersheds(i)%gw%res)
            if (self%mask_watershed(i) .and. (.not. bas(i)%is_confluence)) then
                bas(i)%correction%rainfall = param(itmp + 1) 
                bas(i)%correction%pet = param(itmp + 2)
                ! Divide by 10 for coming back to true value
                param(itmp + 3) = param(itmp + 3) * (1 / 10.)
                bas(i)%correction%area = param(itmp + 3)
                bas(i)%river%concentration%time = param(itmp + 4)
                bas(i)%river%propagation%time = param(itmp + 5) 
                bas(i)%thornthwaite%capacity = param(itmp + 6) 
                bas(i)%edijatno%capacity = param(itmp + 7)
                !param(itmp + 8) = param(itmp + 8) * (1 / 10.)
                bas(i)%pumping%river%halflife_rise%time = param(itmp + 8)
                !param(itmp + 9) = param(itmp + 9) * (1 / 10.)
                bas(i)%pumping%river%halflife_fall%time = param(itmp + 9)
                bas(i)%pumping%gw%halflife_rise%time = param(itmp + 10)
                bas(i)%pumping%gw%halflife_fall%time = param(itmp + 11)
                bas(i)%transfer%halflife%time = param(itmp + 12)
                bas(i)%transfer%runoffseepage = param(itmp + 13) 
                bas(i)%transfer%overflow%threshold = param(itmp + 14) 
                bas(i)%transfer%overflow%halflife%time = param(itmp + 15) 
                bas(i)%gw%storage%coefficient = param(itmp + 16)
                bas(i)%snow%max_retention = param(itmp + 17)
                bas(i)%snow%soil_melting = param(itmp + 18)
                bas(i)%snow%correction%temperature = param(itmp + 19)
                bas(i)%snow%correction%evaporation = param(itmp + 20)
                bas(i)%snow%correction%rainfall_melting = param(itmp + 21)
                bas(i)%snow%degree_day%coefficient = param(itmp + 22)
                bas(i)%snow%degree_day%temperature = param(itmp + 23)
                do k = 1, nres
                    bas(i)%gw%res(k)%halflife%tdrain = param(itmp + 24 + (k - 1) * 5)
                    bas(i)%gw%res(k)%halflife%tbaseflow = param(itmp + 25 + (k - 1) * 5)
                    bas(i)%gw%res(k)%exchanges = param(itmp + 26 + (k - 1) * 5)
                    bas(i)%gw%res(k)%overflow%halflife%time = param(itmp + 27 + (k - 1) * 5)
                    bas(i)%gw%res(k)%overflow%threshold = param(itmp + 28 + (k - 1) * 5)
                enddo
            endif
            itmp = itmp + 28 + (nres - 1) * 5
        enddo

        end associate
    end subroutine

    subroutine get_param(self)
        class(rosenbrock), intent(inout) :: self

        integer :: i, k
        integer :: nres
        integer :: itmp

        associate(bas => self%sim%watershed_tree%watersheds)
        itmp = 0
        do i = 1, self%sim%watershed_tree%nwatershed
            nres = size(self%sim%watershed_tree%watersheds(i)%gw%res)
            if (self%mask_watershed(i) .and. (.not. bas(i)%is_confluence)) then
                param(itmp + 1) = bas(i)%correction%rainfall
                param(itmp + 2) = bas(i)%correction%pet
                param(itmp + 3) = bas(i)%correction%area
                ! Multiply by 10 for increasing amplitude
                ! during optimization
                param(itmp + 3) = param(itmp + 3) * 10.
                param(itmp + 4) = bas(i)%river%concentration%time
                param(itmp + 5) = bas(i)%river%propagation%time
                param(itmp + 6) = bas(i)%thornthwaite%capacity
                param(itmp + 7) = bas(i)%edijatno%capacity
                param(itmp + 8) = bas(i)%pumping%river%halflife_rise%time
                !param(itmp + 8) = param(itmp + 8) * 10.
                param(itmp + 9) = bas(i)%pumping%river%halflife_fall%time
                !param(itmp + 9) = param(itmp + 9) * 10.
                param(itmp + 10) = bas(i)%pumping%gw%halflife_rise%time
                param(itmp + 11) = bas(i)%pumping%gw%halflife_fall%time
                param(itmp + 12) = bas(i)%transfer%halflife%time
                param(itmp + 13) = bas(i)%transfer%runoffseepage
                param(itmp + 14) = bas(i)%transfer%overflow%threshold
                param(itmp + 15) = bas(i)%transfer%overflow%halflife%time
                param(itmp + 16) = bas(i)%gw%storage%coefficient
                param(itmp + 17) = bas(i)%snow%max_retention
                param(itmp + 18) = bas(i)%snow%soil_melting
                param(itmp + 19) = bas(i)%snow%correction%temperature
                param(itmp + 20) = bas(i)%snow%correction%evaporation
                param(itmp + 21) = bas(i)%snow%correction%rainfall_melting
                param(itmp + 22) = bas(i)%snow%degree_day%coefficient
                param(itmp + 23) = bas(i)%snow%degree_day%temperature
                do k = 1, nres
                    param(itmp + 24 + (k - 1) * 5) = bas(i)%gw%res(k)%halflife%tdrain
                    param(itmp + 25 + (k - 1) * 5) = bas(i)%gw%res(k)%halflife%tbaseflow
                    param(itmp + 26 + (k - 1) * 5) = bas(i)%gw%res(k)%exchanges
                    param(itmp + 27 + (k - 1) * 5) = bas(i)%gw%res(k)%overflow%halflife%time
                    param(itmp + 28 + (k - 1) * 5) = bas(i)%gw%res(k)%overflow%threshold
                enddo
            endif
            itmp = itmp + 28 + (nres - 1) * 5
        enddo
        end associate
    end subroutine 

    subroutine get_param_opti(param_opti)
        type(parameter), intent(out) :: param_opti(:)

        integer :: i, j

        j = 1
        do i = 1, size(param)
            if (param(i)%opti) then
                param_opti(j) = param(i)
                j = j + 1
            endif
        enddo
    end subroutine

    subroutine set_param_opti(param_opti)
        type(parameter), intent(in):: param_opti(:)

        integer :: i, j

        j = 1
        do i = 1, size(param)
            if (param(i)%opti) then
                param(i) = param_opti(j)
                j = j + 1
            endif
        enddo
    end subroutine

    subroutine get_objective(self, objective, fobj_riv)
        class(rosenbrock), intent(inout) :: self
        real, intent(inout) :: objective
        procedure(objective_function) :: fobj_riv
        real, allocatable :: na_river(:)
        real, allocatable :: na_gw(:)
        type(output) :: tmp_out

        real :: tmp

        associate(bas => self%sim%watershed_tree%watersheds, &
            oc => self%sim%outputc, &
            ic => self%sim%inputc)
        
        tmp = 0
        objective = 0
        allocate(na_gw(self%sim%watershed_tree%nwatershed))
        allocate(na_river(self%sim%watershed_tree%nwatershed))

        if (any(bas(mask_index_watershed(:))%river%weight /= 0.)) then
            tmp_out = oc%riverflow
            call tmp_out%transform(self%opt%transformation)
            ! na_river only computed for mask_index_watershed
            na_river = fobj_riv( &
                self%riverobs%data( &
                    self%iopti_start:self%iopti_end, mask_index_watershed(:) &
                ), &
                tmp_out%data( &
                    self%iopti_start:self%iopti_end, mask_index_watershed(:) &
                ), &
                tmp_out%nodata &
            )
            tmp = tmp + sum(bas(mask_index_watershed(:))%river%weight, mask=na_river(:) /= 1e+20)
        endif
            
        if (any(bas(mask_index_watershed(:))%gw%weight /= 0.)) then
            tmp_out = oc%watertable
            ! na_gw only computed for mask_index_watershed
            na_gw = nse( &
                ic%groundwaterobs%data( &
                    self%iopti_start:self%iopti_end, mask_index_watershed(:) &
                ), &
                tmp_out%data( &
                    self%iopti_start:self%iopti_end, mask_index_watershed(:) &
                ), &
                tmp_out%nodata &
            )
            tmp = tmp +  sum(bas(mask_index_watershed(:))%gw%weight, mask=na_gw(:) /= 1e+20)
        endif

        if (any(bas(mask_index_watershed(:))%river%weight /= 0.)) then
            objective = objective - &
                sum( &
                    na_river(:) * bas(mask_index_watershed(:))%river%weight / tmp, &
                    mask=na_river(:) /= 1e+20 &
                )
        endif

        if (any(bas(mask_index_watershed(:))%gw%weight /= 0.)) then
            objective = objective - &
                sum( &
                    na_gw(:) * bas(mask_index_watershed(:))%gw%weight / tmp, &
                    mask=na_gw(:) /= 1e+20 &
                )
        endif

        end associate
    end subroutine

    subroutine foptim(self, xpar, iter, f1, xprim)
        class(rosenbrock), intent(inout) :: self
        type(parameter), intent(in) :: xpar(:)
        integer, intent(in) :: iter
        real, intent(out) :: f1
        type(parameter), intent(inout) :: xprim(:)

        type(states_collection) :: init_spinup_states
        type(tree) :: tree_save

        tree_save = self%sim%watershed_tree

        if (iter > 0) then
            ! Transfer from xpar(:) to param(:) (only optimized values)
            call set_param_opti(xpar)
            ! Equalize values according to sameas for param(:)
            call self%set_param_sameas_values()
            ! Transfer parameters from param(:) to simulation
            call self%set_param()
        endif

        call self%sim%outputc%init_to_zeros()

        call self%sim%apply_spinup( &
            self%init_statesc, init_spinup_states &
        )
        call self%sim%local_run( &
            init_spinup_states, &
            self%sim%sim_opts%istarting_date, &
            self%sim%ntimestep &
        )
        call self%regressions()

        ! Set threshold effect only for parameter opti = True
        ! inside simulation (not in param)
        call self%threshold_effect()

        ! Transfer parameters from simulation to param(:)
        call self%get_param()
        ! Transfer optimized parameters from param(:) to xprim(:)
        call get_param_opti(xprim)
        if (self%opt%objective_function == 'nse') then
            call self%get_objective(f1, nse)
        else if (self%opt%objective_function == 'kge') then
            call self%get_objective(f1, kge)
        else if (self%opt%objective_function == 'kge_2012') then
            call self%get_objective(f1, kge_2012)
        endif

        if (f1 >= f1_prec + 1e-6) then
            ! No gain so we take the previous parameters
            self%sim%watershed_tree = tree_save
        else
            f1_prec = f1
        endif

        if (self%opt%verbose) then
            write(stdout, "(A10, I0, A23, F9.6)") "Iteration ", iter, ": objective function = ", -f1_prec
        endif
    end subroutine

    subroutine threshold_effect(self)
        class(rosenbrock), intent(inout) :: self
        
        integer :: i, j

        associate(bas => self%sim%watershed_tree%watersheds)
        do i = 1, self%sim%watershed_tree%nwatershed
            associate(p => bas(i)%snow)
            if (p%correction%temperature%opti .and. (p%h_max <= 0.0)) then
                p%correction%temperature%value = max( &
                    -self%sim%t_min + 0.05, p%correction%temperature%lower &
                )
            endif
            end associate

            call apply_threshold( &
                bas(i)%edijatno%capacity, bas(i)%edijatno%sw_max &
            )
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

    subroutine rosace_argum_tol_opt(self, tol, no_rota)
        class(rosenbrock), intent(inout) :: self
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
        xpar(:) = xprim(:)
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
                e(:) = 0.1
                a3(:) = 2.
                d(:) = 0.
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
                    xpar(:) = xp(:)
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
                    xpar(:) = xprim(:)
                    df = f0 - f1
                    if (lh /= 1) then
                        ! Ici : On ne touche pas une Borne
                        if (abs(df) < tol*tol) then
                            ! Le gain est strictement nul numériquement
                            ! => On ne modifie ni le paramètre, ni le pas => Stagne.
                            ! (On a peut être un effet de seuil)
                            ! (On avait multiplié E par 3 => On le redivise)
                            e(j) = e(j) / 3.
                            xpar(:) = xp(:)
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

end module mod_rosenbrock