module mod_rosenbrock
    use mod_optimization
    use mod_opti_simulation
    use mod_parameter
    use mod_criteria, only : nash, kge, kge_2012
    use mod_input
    use mod_output
    use mod_common_record
    use mod_ridge_regression
    use mod_states_control

    implicit none

    type(parameter), private, allocatable :: param(:)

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
        logical, allocatable :: mask_basin(:)
        logical :: skip
        type(optimization) :: opt
        type(states_control) :: init_statesc
    contains
        procedure :: init => init_rosen
        procedure :: finalize => finalize_rosen
        procedure :: update_mask
        procedure :: rosace_argum_tol_opt
        procedure, private :: foptim
        procedure, private :: check_opti_obs
        procedure, private :: check_opti_date
        procedure, private :: regressions
        procedure, private :: correlation_watertable
        procedure, private :: correlation_riverflow
        procedure, private :: get_param_opti
        procedure, private :: set_param_opti
        procedure, private :: get_objective
        procedure, private :: get_param
        procedure, private :: process_sameas
        procedure, private :: init_sameas
    end type

contains

    subroutine init_rosen(self, sim, init_statesc, opt, error)
        class(rosenbrock), intent(inout) :: self
        type(opti_simulation), intent(in) :: sim
        type(states_control), intent(in) :: init_statesc
        type(optimization), intent(in) :: opt
        type(error_type), allocatable, intent(out) :: error

        real :: dt
        integer :: i, j
        character(len=1024) :: fmt
        integer, allocatable :: npara(:)

        if (.not. associated(sim%inputc)) then
            write(fmt, *) "No inputs for simulation"
            call fatal_error(error, trim(fmt))
            return
        endif
        self%sim = sim
        self%iopti_start = 1
        self%iopti_end = size(sim%inputc%rainfall%dates)
        self%opt = opt
        self%init_statesc = init_statesc

        associate(bas => self%sim%basin_tree%basins)

        if ((self%opt%objective_function /= 'nse') .and. &
            (self%opt%objective_function /= 'kge') .and. &
            (self%opt%objective_function /= 'kge_2012')) then
            write(fmt, *)"Objective function ", self%opt%objective_function," is not available."
            call fatal_error(error, trim(fmt))
            return
        endif

        allocate(npara(sim%basin_tree%nbasin- self%sim%basin_tree%nconfl))

        do i = 1, self%sim%basin_tree%nbasin - self%sim%basin_tree%nconfl
            npara(i) = 23
            do j = 1, size(bas(i)%gw%res)
                npara(i) = npara(i) + 5
            enddo
        enddo

        if (allocated(param)) deallocate(param)
        allocate(param(sum(npara)))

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
            dt = real(sim%deltat(1)%total_seconds())
            if (.not. all(sim%deltat%total_seconds() == dt)) then
                call fatal_error(error, ("Area optimization through regression &
                                   & not allowed with variable timesteps"))
                return
            endif
        endif

        call self%check_opti_date(opt%starting_date, self%iopti_start, error)
        if (allocated(error)) return

        call self%check_opti_date(opt%ending_date, self%iopti_end, error)
        if (allocated(error)) return

        if (allocated(self%sim%inputc%riverobs%data)) then
            self%riverobs = self%sim%inputc%riverobs
            call self%riverobs%transform(opt%transformation)
        endif

        do i = 1, self%sim%basin_tree%nbasin
            if(bas(i)%gw%storage%regression .and. (bas(i)%gw%storage%coefficient%opti)) then
                bas(i)%gw%storage%opti_regression = .true.
                bas(i)%gw%storage%coefficient%opti = .false.
            endif
        enddo

        call self%init_sameas()

        end associate

        if ((opt%cycles > 0) .and. (self%iopti_start > 1)) then
            do i = 1, opt%cycles
                call self%sim%local_run( &
                    self%init_statesc, 1, self%iopti_start - 1 &
                )
            enddo
        endif

    end subroutine

    subroutine finalize_rosen(self, sim)
        class(rosenbrock), intent(inout) :: self
        type(opti_simulation), intent(inout) :: sim

        integer :: i

        associate(bas => self%sim%basin_tree%basins)

        do i = 1, self%sim%basin_tree%nbasin
            if (bas(i)%gw%storage%opti_regression) then
                bas(i)%gw%storage%coefficient%opti = .true.
            endif
        enddo

        sim%basin_tree%basins(:) = self%sim%basin_tree%basins(:)

        end associate
    end subroutine

    subroutine check_opti_date(self, date, iopti, error)
        class(rosenbrock), intent(inout) :: self
        type(datetime), intent(in) :: date
        integer, intent(out) :: iopti
        type(error_type), allocatable, intent(out) :: error
        type(datetime) :: default

        integer :: iopti_gw = 0
        integer :: iopti_river = 0
        integer :: i

        default = datetime(1900, 1, 1)

        if (date /= default) then
            if (allocated(self%sim%inputc%riverobs%dates)) then
                do i = 1, size(self%sim%inputc%riverobs%dates)
                    if (self%sim%inputc%riverobs%dates(i) == date) then
                        iopti_river = i
                        exit
                    endif
                enddo
            endif

            if (allocated(self%sim%inputc%groundwaterobs%dates)) then
                do i = 1, size(self%sim%inputc%groundwaterobs%dates)
                    if (self%sim%inputc%groundwaterobs%dates(i) == date) then
                        iopti_gw = i
                        exit
                    endif
                enddo
            endif

            iopti = max(iopti_river, iopti_gw)

            if (iopti == 0) then
                call fatal_error(error, &
                    'Starting or ending date of optimization &
                    & not included in the simulation timesteps.' &
                )
                return
            endif
        endif
    end subroutine

    subroutine update_mask(self, mask_basin, error)
        class(rosenbrock), intent(inout) :: self
        logical, intent(in) :: mask_basin(:)
        type(error_type), allocatable, intent(out) :: error

        if (.not. allocated(self%mask_basin)) &
            allocate(self%mask_basin(size(mask_basin)))
        self%mask_basin(:) = mask_basin(:)
        self%skip = .false.
        call self%check_opti_obs(error)
        if (allocated(error)) return

        param(:) = parameter()
        call self%get_param()
        self%n = count(param%opti)
        if (self%n == 0) then
                call fatal_error(error, &
                    'No parameters to optimize!' &
                )
                return
        endif
    end subroutine

    subroutine check_opti_obs(self, error)
        class(rosenbrock), intent(inout) :: self
        type(error_type), allocatable, intent(out) :: error

        integer, allocatable :: tmp(:)
        integer :: i, j 
        character(len=:), allocatable :: message
        character(len=1000) :: yybasin

        associate(bas => self%sim%basin_tree%basins)

        allocate(tmp(count(self%mask_basin)))
        j = 1
        do i = 1, self%sim%basin_tree%nbasin
            if (self%mask_basin(i)) then
                tmp(j) = i
                j = j + 1
            endif
        enddo

        if (all(bas(tmp(:))%river%weight == 0.) .and. &
            all(bas(tmp(:))%gw%weight == 0.)) then
            message = "All weights are equal to zero for optimization of basins:"
            do i = 1, size(tmp)
                write(yybasin, '(A, X, I0)') tmp(i)
                message = message // trim(yybasin)
            enddo
            call fatal_error(error, trim(message))
            return
        endif

        associate(robs => self%sim%inputc%riverobs, &
            gwobs => self%sim%inputc%groundwaterobs)
        do i = 1, size(tmp)
            if (bas(tmp(i))%river%weight /= 0.) then
                if (all(robs%data(self%iopti_start:self%iopti_end, tmp(i)) == &
                    robs%nodata)) then
                    self%skip = .true.
                    exit
                endif
            endif
            if (bas(tmp(i))%gw%weight /= 0.) then
                if (all(gwobs%data(self%iopti_start:self%iopti_end, tmp(i)) == &
                    gwobs%nodata)) then
                    self%skip = .true.
                    exit
                endif
            endif
        enddo
        end associate

        if (self%skip) then
            message = 'No observations available for optimization of basins:'
            do i = 1, size(tmp)
                write(yybasin, '(X, I0)') tmp(i)
                message = message // trim(yybasin)
            enddo
            call fatal_error(error, trim(message))
            return
        endif

        end associate
    end subroutine

    subroutine regressions(self)
        class(rosenbrock), intent(inout) :: self

        integer :: i, j

        if (allocated(self%sim%inputc%groundwaterobs%data)) then
            do i = 1, self%sim%basin_tree%nbasin
                call self%correlation_watertable( &
                    i, &
                    self%sim%inputc%groundwaterobs%data(:, i), &
                    self%sim%inputc%groundwaterobs%nodata &
                )
            enddo

            call self%sim%watertable_simulation()
        endif

        associate(basins => self%sim%basin_tree%basins, &
            oc => self%sim%outputc)

        self%sim%rdelay(:, :) = 0.0
        do i = 1, maxval(basins%strahler_order)
            self%sim%mask(:) = .false.
            where(basins(:)%strahler_order == i) self%sim%mask(:) = .true.
            do while (any(self%sim%mask))
                do j = 1, self%sim%basin_tree%nbasin
                    if (self%sim%mask(j)) then
                        if (basins(j)%is_source) then
                            call self%correlation_riverflow( &
                                j, self%sim%inputc%riverobs%data(:, j), &
                                self%sim%inputc%riverobs%nodata &
                            )
                            call self%sim%riverflow_sum(j)
                            self%sim%mask(j) = .false.
                        else if (.not. all(self%sim%mask(basins(j)%iupstream))) then
                            self%sim%rdelay(:, 1:size(basins(j)%iupstream)) = &
                                self%sim%delayed_data(j)
                            self%sim%delayed_riverflow(:) = &
                                sum(self%sim%rdelay(:, 1:size(basins(j)%iupstream)), dim=2)
                            call self%correlation_riverflow( &
                                j, &
                                self%sim%inputc%riverobs%data(:, j) - self%sim%delayed_riverflow(:), &
                                self%sim%inputc%riverobs%nodata &
                            )
                            call self%sim%riverflow_sum(j)
                            oc%riverflow%data(:, j) = oc%riverflow%data(:, j) + &
                                self%sim%delayed_riverflow(:)
                            self%sim%mask(j) = .false.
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
            basins => self%sim%basin_tree%basins, &
            dt => self%sim%deltat(:)%total_seconds(), &
            oc => self%sim%outputc &
        )

        n = 0

        if (basins(ibas)%river%area%opti) then
            n = n + 1
            ipos_area = n
        endif
        if (basins(ibas)%pumping%river%coefficient%opti) then
            n = n + 1
            ipos_pump_coef = n
        endif
        if (basins(ibas)%river%minimum_riverflow%opti) then
            n = n + 1
            ipos_min_flow = n
            if (.not. basins(ibas)%river%area%opti) then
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
                basins(ibas)%river%area%value * 1e+3 * tmp(:) / real(dt(1)) ! mm/dt => m3/s and km2 => m2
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
                ridge%y%value(:) = ridge%y%value(:) - basins(ibas)%pumping%river%coefficient%value * tmp(:)
            endif
        endif

        if (ipos_min_flow > 0) then
            ridge%x(ipos_min_flow)%value = [(1, i=1, m)]
        endif

        call ridge%standardize()

        if (.not. all(ridge%x%std == 0)) then
            ! Not possible if infinite slope
            if (((ipos_min_flow> 0) .and. n > 2)) then
                call ridge%quasi_newton_ridge(0.5, 0.1, 100, r)
            else if (n > 1) then
                call ridge%quasi_newton_ridge(0.5, 0.1, 100, r)
            else
                call ridge%quasi_newton_ridge(0., 0., 0, r)
            endif
            call ridge%destandardize()

            if (basins(ibas)%river%area%opti) then
                basins(ibas)%river%area%value = ridge%s(ipos_area)  * 1e-3 * real(dt(1)) ! m3/mm to km2
            endif
            if (basins(ibas)%river%minimum_riverflow%opti) then
                basins(ibas)%river%minimum_riverflow%value = max(ridge%s(ipos_min_flow), 0.)
            endif
            if (basins(ibas)%pumping%river%coefficient%opti) then
                basins(ibas)%pumping%river%coefficient%value = ridge%s(ipos_pump_coef)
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
        integer :: ipos_storage = 0
        integer :: ipos_base_level = 0
        integer :: ipos_pump_coef = 0
        real :: r


        associate(basins => self%sim%basin_tree%basins, &
            nres => self%sim%basin_tree%basins(ibas)%gw%watertable_reservoir, &
            oc => self%sim%outputc &
        )

        n = 0

        if (basins(ibas)%gw%storage%opti_regression) then
            n = n + 1
            ipos_storage = n
        endif
        if (basins(ibas)%pumping%gw%coefficient%opti) then
            n = n + 1
            ipos_pump_coef = n
        endif
        if (basins(ibas)%gw%base_level%opti) then
            n = n + 1
            ipos_base_level = n
            if (.not. basins(ibas)%gw%storage%opti_regression) then
                n = n + 1
                ipos_storage = n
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
            oc%gw_state(nres)%data( &
                self%iopti_start:self%iopti_end, &
                ibas &
            ), &
            y(self%iopti_start:self%iopti_end) /= nodata &
        )

        if (ipos_storage > 0) then
            ridge%x(ipos_storage)%value = tmp(:)
        else
            ridge%y%value = ridge%y%value - tmp(:) * 0.1 &
                / basins(ibas)%gw%storage%coefficient%value
        endif

        if (allocated(self%sim%groundwaterpumping%data)) then
            tmp(:) = pack( &
                self%sim%groundwaterpumping%data( &
                    self%iopti_start:self%iopti_end, &
                    ibas &
                ), &
                y(self%iopti_start:self%iopti_end) /= nodata &
            )

            if (ipos_pump_coef > 0) then
                ridge%x(ipos_pump_coef)%value = tmp(:)
            else
                ridge%y%value(:) = ridge%y%value(:) - tmp(:) * &
                    basins(ibas)%pumping%gw%coefficient%value
            endif
        endif

        if (ipos_base_level > 0) then
            ridge%x(ipos_base_level)%value = [(1, i=1, m)]
        endif

        call ridge%standardize()

        if (.not. all(ridge%x%std == 0)) then
            ! Not possible if infinite slope
            if (((ipos_base_level > 0) .and. n > 2)) then
                call ridge%quasi_newton_ridge(0.5, 0.1, 100, r)
            else if (n > 1) then
                call ridge%quasi_newton_ridge(0.5, 0.1, 100, r)
            else
                call ridge%quasi_newton_ridge(0., 0., 0, r)
            endif
            call ridge%destandardize()

            if (basins(ibas)%gw%base_level%opti) then
                basins(ibas)%gw%base_level%value = ridge%s(ipos_base_level)
            endif
            if (basins(ibas)%gw%storage%opti_regression) then
                basins(ibas)%gw%storage%coefficient%value = max(1. / (1000 * ridge%s(ipos_storage)), 0.) * 100
            endif
            if (basins(ibas)%pumping%gw%coefficient%opti) then
                basins(ibas)%pumping%gw%coefficient%value = ridge%s(ipos_pump_coef)
            endif
        endif

        end associate
    end subroutine

    subroutine init_sameas(self)
        class(rosenbrock), intent(inout) :: self

        integer :: i, j

        associate(basins => self%sim%basin_tree%basins)

        where(basins(:)%correction%area%sameas /= 0) &
            basins(:)%correction%area%opti = .false.
        where(basins(:)%correction%rainfall%sameas /= 0) &
            basins(:)%correction%rainfall%opti = .false.
        where(basins(:)%correction%pet%sameas /= 0) &
            basins(:)%correction%pet%opti = .false.
        where(basins(:)%river%concentration%time%sameas /= 0) &
            basins(:)%river%concentration%time%opti = .false.
        where(basins(:)%river%propagation%time%sameas /= 0) &
            basins(:)%river%propagation%time%opti = .false.
        where(basins(:)%thornthwaite%capacity%sameas /= 0) &
            basins(:)%thornthwaite%capacity%opti = .false.
        where(basins(:)%edijatno%capacity%sameas /= 0) &
            basins(:)%edijatno%capacity%opti = .false.
        where(basins(:)%pumping%river%halflife_rise%time%sameas /= 0) &
            basins(:)%pumping%river%halflife_rise%time%opti = .false.
        where(basins(:)%pumping%river%halflife_fall%time%sameas /= 0) &
            basins(:)%pumping%river%halflife_fall%time%opti = .false.
        where(basins(:)%pumping%gw%halflife_rise%time%sameas /= 0) &
            basins(:)%pumping%gw%halflife_rise%time%opti = .false.
        where(basins(:)%pumping%gw%halflife_fall%time%sameas /= 0) &
            basins(:)%pumping%gw%halflife_fall%time%opti = .false.
        where(basins(:)%transfer%halflife%time%sameas /= 0) &
            basins(:)%transfer%halflife%time%opti = .false.
        where(basins(:)%transfer%runoffseepage%sameas /= 0) &
            basins(:)%transfer%runoffseepage%opti = .false.
        where(basins(:)%transfer%overflow%threshold%sameas /= 0) &
            basins(:)%transfer%overflow%threshold%opti = .false.
        where(basins(:)%transfer%overflow%halflife%time%sameas /= 0) &
            basins(:)%transfer%overflow%halflife%time%opti = .false.
        where(basins(:)%gw%storage%coefficient%sameas /= 0) &
            basins(:)%gw%storage%coefficient%opti = .false.
        where(basins(:)%snow%max_retention%sameas /= 0) &
            basins(:)%snow%max_retention%opti = .false.
        where(basins(:)%snow%soil_melting%sameas /= 0) &
            basins(:)%snow%soil_melting%opti = .false.
        where(basins(:)%snow%correction%temperature%sameas /= 0) &
            basins(:)%snow%correction%temperature%opti = .false.
        where(basins(:)%snow%correction%evaporation%sameas /= 0) &
            basins(:)%snow%correction%evaporation%opti = .false.
        where(basins(:)%snow%correction%rainfall_melting%sameas /= 0) &
            basins(:)%snow%correction%rainfall_melting%opti = .false.
        where(basins(:)%snow%degree_day%coefficient%sameas /= 0) &
            basins(:)%snow%degree_day%coefficient%opti = .false.
        where(basins(:)%snow%degree_day%temperature%sameas /= 0) &
            basins(:)%snow%degree_day%temperature%opti = .false.
        do i = 1, self%sim%basin_tree%nbasin
            do j = 1, size(self%sim%basin_tree%basins(i)%gw%res)
                if (basins(i)%gw%res(j)%halflife%tdrain%sameas /= 0) then
                    basins(i)%gw%res(j)%halflife%tdrain%opti = .false.
                endif
                if (basins(i)%gw%res(j)%halflife%tbaseflow%sameas /= 0) then
                    basins(i)%gw%res(j)%halflife%tbaseflow%opti = .false.
                endif
                if (basins(i)%gw%res(j)%exchanges%sameas /= 0) then
                    basins(i)%gw%res(j)%exchanges%opti = .false.
                endif
                if (basins(i)%gw%res(j)%overflow%halflife%time%sameas /= 0) then
                    basins(i)%gw%res(j)%overflow%halflife%time%opti = .false.
                endif
                if (basins(i)%gw%res(j)%overflow%threshold%sameas /= 0) then
                    basins(i)%gw%res(j)%overflow%threshold%opti = .false.
                endif
            enddo
        enddo

        end associate
    end subroutine
    
    subroutine apply_sameas(par, id, val)
        type(parameter), intent(inout) :: par(:)
        integer, intent(in) :: id
        real, intent(in) :: val

        where(par(:)%sameas == id) par(:)%value = val
    end subroutine

    subroutine process_sameas(self)
        class(rosenbrock), intent(inout) :: self

        integer :: nres
        integer :: i, j, k
        type(parameter), allocatable :: ttime(:)

        associate(basins => self%sim%basin_tree%basins)

        allocate(ttime(self%sim%basin_tree%nbasin))

        do i = 1, self%sim%basin_tree%nbasin
            nres = size(basins(i)%gw%res)
            call apply_sameas(basins(:)%correction%rainfall, &
                 basins(i)%id_basin, basins(i)%correction%rainfall%value)
            call apply_sameas(basins(:)%correction%pet, &
                basins(i)%id_basin, basins(i)%correction%pet%value)
            call apply_sameas(basins(:)%correction%area, &
                basins(i)%id_basin, basins(i)%correction%area%value)
            call apply_sameas(basins(:)%river%concentration%time, &
                basins(i)%id_basin, basins(i)%river%concentration%time%value)
            call apply_sameas(basins(:)%river%propagation%time, &
                basins(i)%id_basin, basins(i)%river%propagation%time%value)
            call apply_sameas(basins(:)%thornthwaite%capacity, &
                basins(i)%id_basin, basins(i)%thornthwaite%capacity%value)
            call apply_sameas(basins(:)%edijatno%capacity, &
                basins(i)%id_basin, basins(i)%edijatno%capacity%value)
            call apply_sameas(basins(:)%pumping%river%halflife_rise%time, &
                basins(i)%id_basin, basins(i)%pumping%river%halflife_rise%time%value)
            call apply_sameas(basins(:)%pumping%river%halflife_fall%time, &
                basins(i)%id_basin, basins(i)%pumping%river%halflife_fall%time%value)
            call apply_sameas(basins(:)%pumping%gw%halflife_rise%time, &
                basins(i)%id_basin, basins(i)%pumping%gw%halflife_rise%time%value)
            call apply_sameas(basins(:)%pumping%gw%halflife_fall%time, &
                basins(i)%id_basin, basins(i)%pumping%gw%halflife_fall%time%value)
            call apply_sameas(basins(:)%transfer%halflife%time, &
                basins(i)%id_basin, basins(i)%transfer%halflife%time%value)
            call apply_sameas(basins(:)%transfer%runoffseepage, &
                basins(i)%id_basin, basins(i)%transfer%runoffseepage%value)
            call apply_sameas(basins(:)%transfer%overflow%threshold, &
                basins(i)%id_basin, basins(i)%transfer%overflow%threshold%value)
            call apply_sameas(basins(:)%transfer%overflow%halflife%time, &
                basins(i)%id_basin, basins(i)%transfer%overflow%halflife%time%value)
            call apply_sameas(basins(:)%gw%storage%coefficient, &
                basins(i)%id_basin, basins(i)%gw%storage%coefficient%value)
            call apply_sameas(basins(:)%snow%max_retention, &
                basins(i)%id_basin, basins(i)%snow%max_retention%value)
            call apply_sameas(basins(:)%snow%soil_melting, &
                basins(i)%id_basin, basins(i)%snow%soil_melting%value)
            call apply_sameas(basins(:)%snow%correction%temperature, &
                basins(i)%id_basin, basins(i)%snow%correction%temperature%value)
            call apply_sameas(basins(:)%snow%correction%evaporation, &
                basins(i)%id_basin, basins(i)%snow%correction%evaporation%value)
            call apply_sameas(basins(:)%snow%correction%rainfall_melting, &
                basins(i)%id_basin, basins(i)%snow%correction%rainfall_melting%value)
            call apply_sameas(basins(:)%snow%degree_day%coefficient, &
                basins(i)%id_basin, basins(i)%snow%degree_day%coefficient%value)
            call apply_sameas(basins(:)%snow%degree_day%temperature, &
                basins(i)%id_basin, basins(i)%snow%degree_day%temperature%value)

            do j = 1, nres
                ttime = [(basins(k)%gw%res(j)%halflife%tdrain, &
                    k = 1, self%sim%basin_tree%nbasin)]
                call apply_sameas(ttime, &
                    basins(i)%id_basin, basins(i)%gw%res(j)%halflife%tdrain%value)
                ttime = [(basins(k)%gw%res(j)%halflife%tbaseflow, &
                    k = 1, self%sim%basin_tree%nbasin)]
                call apply_sameas(ttime, &
                    basins(i)%id_basin, basins(i)%gw%res(j)%halflife%tbaseflow%value)
                ttime = [(basins(k)%gw%res(j)%exchanges, &
                    k = 1, self%sim%basin_tree%nbasin)]
                call apply_sameas(ttime, &
                    basins(i)%id_basin, basins(i)%gw%res(j)%exchanges%value)
                ttime = [(basins(k)%gw%res(j)%overflow%halflife%time, &
                    k = 1, self%sim%basin_tree%nbasin)]
                call apply_sameas(ttime, &
                    basins(i)%id_basin, basins(i)%gw%res(j)%overflow%halflife%time%value)
                ttime = [(basins(k)%gw%res(j)%overflow%threshold, &
                    k = 1, self%sim%basin_tree%nbasin)]
                call apply_sameas(ttime, &
                    basins(i)%id_basin, basins(i)%gw%res(j)%overflow%threshold%value)
            enddo
        enddo
        end associate
    end subroutine

    subroutine get_param(self)
        class(rosenbrock), intent(inout) :: self

        integer :: i, k
        integer :: nres
        integer :: itmp

        associate(bas => self%sim%basin_tree%basins)
        itmp = 0
        do i = 1, size(bas)
            if (self%mask_basin(i) .and. (.not. bas(i)%is_confluence)) then
                nres = size(self%sim%basin_tree%basins(i)%gw%res)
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
                itmp = itmp + 28 + (nres - 1) * 5
            endif
        enddo
        end associate
    end subroutine 

    subroutine get_param_opti(self, param_opti)
        class(rosenbrock), intent(inout) :: self
        type(parameter), intent(out) :: param_opti(:)

        integer :: i, j

        call self%get_param()

        j = 1
        do i = 1, size(param)
            if (param(i)%opti) then
                param_opti(j) = param(i)
                j = j + 1
            endif
        enddo
    end subroutine

    subroutine set_param_opti(self, param_opti)
        class(rosenbrock), intent(inout) :: self
        type(parameter), intent(in):: param_opti(:)

        integer :: i, j, k
        integer :: nres
        integer :: itmp

        associate(bas => self%sim%basin_tree%basins)

        j = 1
        do i = 1, size(param)
            if (param(i)%opti) then
                param(i) = param_opti(j)
                j = j + 1
            endif
        enddo

        itmp = 0
        do i = 1, size(bas)
            if (self%mask_basin(i) .and. (.not. bas(i)%is_confluence)) then
                nres = size(self%sim%basin_tree%basins(i)%gw%res)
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
                itmp = itmp + 28 + (nres - 1) * 5
            endif
        enddo

        end associate
    end subroutine

    subroutine get_objective(self, objective, fobj_riv)
        class(rosenbrock), intent(inout) :: self
        real, intent(inout) :: objective
        procedure(objective_function) :: fobj_riv
        real, allocatable :: na_river(:)
        real, allocatable :: na_gw(:)
        type(output) :: tmp_out

        real :: tmp

        associate(bas => self%sim%basin_tree%basins, &
            oc => self%sim%outputc, &
            ic => self%sim%inputc)
        
        tmp = 0
        objective = 0
        allocate(na_gw(self%sim%basin_tree%nbasin))
        allocate(na_river(self%sim%basin_tree%nbasin))

        if (any(bas(:)%river%weight /= 0.)) then
            tmp_out = oc%riverflow
            call tmp_out%transform(self%opt%transformation)
            na_river = fobj_riv( &
                self%riverobs%data(self%iopti_start:self%iopti_end, :), &
                tmp_out%data(self%iopti_start:self%iopti_end, :), &
                tmp_out%nodata &
            )
            tmp = tmp + sum(bas(:)%river%weight, mask=na_river(:) /= 1e+20)
        endif
            
        if (any(bas(:)%gw%weight /= 0.)) then
            tmp_out = oc%watertable
            na_gw = nash( &
                ic%groundwaterobs%data(self%iopti_start:self%iopti_end, :), &
                tmp_out%data(self%iopti_start:self%iopti_end, :), &
                tmp_out%nodata &
            )
            tmp = tmp +  sum(bas(:)%gw%weight, mask=na_gw(:) /= 1e+20)
        endif

        if (any(bas(:)%river%weight /= 0.)) then
            objective = objective - sum(na_river * bas(:)%river%weight / tmp, mask=na_river(:) /= 1e+20)
        endif

        if (any(bas(:)%gw%weight /= 0.)) then
            objective = objective - sum(na_gw * bas(:)%gw%weight / tmp, mask=na_gw(:) /= 1e+20)
        endif

        end associate

    end subroutine

    subroutine foptim(self, xpar, ini, f1, xprim)
        class(rosenbrock), intent(inout) :: self
        type(parameter), intent(in) :: xpar(:)
        logical, intent(in) :: ini
        real, intent(out) :: f1
        type(parameter), intent(inout) :: xprim(:)

        if (.not. ini) then
            call self%set_param_opti(xpar)
            call self%process_sameas()
        endif

        call self%sim%local_run( &
            self%init_statesc, 1, self%sim%ntimestep &
        )
        call self%regressions()

        call self%get_param_opti(xprim)
        if (self%opt%objective_function == 'nse') then
            call self%get_objective(f1, nash)
        else if (self%opt%objective_function == 'kge') then
            call self%get_objective(f1, kge)
        else if (self%opt%objective_function == 'kge_2012') then
            call self%get_objective(f1, kge_2012)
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

        if (self%skip) then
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
        call self%foptim(xpar, .true., f1, xprim)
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
                call self%foptim(xpar, .false., f1, xprim)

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