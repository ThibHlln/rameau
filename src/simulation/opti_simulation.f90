module mod_opti_simulation
    use mod_simulation
    use mod_ridge_regression
    use mod_optimization_settings
    use mod_metrics, only : metrics_groundwater, metrics_riverflow
    use mod_states
    use mod_my_date
    use serde_error

    implicit none

    type, extends(simulation) :: opti_simulation
        type(optimization_settings) :: opt
        integer :: iopti_start
        integer :: iopti_end
    contains
        procedure :: init_opti
        procedure :: set_opti_metrics
        procedure :: run_opti
        procedure, private :: check_groundwater_sameas
        procedure, private :: check_opti_date
        procedure, private :: correlation_riverflow
        procedure, private :: correlation_watertable
    end type

contains

    subroutine init_opti(self, opti_start, opti_end, error)
        class(opti_simulation), intent(inout) :: self
        type(my_date), intent(in) :: opti_start
        type(my_date), intent(in) :: opti_end
        type(error_type), allocatable, intent(out) :: error

        integer :: i, j
        real, allocatable :: tmp(:)

        associate(watersheds => self%watershed_tree%watersheds)

        call self%check_opti_date(opti_start%date_sec, self%iopti_start)
        if (self%iopti_start < 0) then
            self%iopti_start = self%sim_opts%istarting_date
        else if (self%iopti_start < self%sim_opts%istarting_date) then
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

        call self%check_opti_date(opti_end%date_sec, self%iopti_end)
        if (self%iopti_end < 0) then
            self%iopti_end = self%ntimestep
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

        ! Check consitence of sameas option for groundwater reservoirs
        do i = 1, self%watershed_tree%nwatershed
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
        enddo

        ! Check data
        if ((.not.allocated(self%inputc%groundwaterobs%data)) .and. &
            (.not. allocated(self%inputc%riverobs%data))) then
            call fatal_error(error, "Observations needed for optimization.")
            return
        endif

        if (allocated(tmp)) deallocate(tmp)
        allocate(tmp(self%watershed_tree%nwatershed))
        tmp = watersheds%river%weight
        if (any(tmp /= 0.) .and. &
            (.not. allocated(self%inputc%riverobs%data))) then
            call fatal_error(error, "River observations needed for optimization.")
            return
        endif

        tmp = watersheds%gw%weight
        if (any(tmp /= 0.) .and. &
            (.not. allocated(self%inputc%groundwaterobs%data))) then
            call fatal_error(error, "Groundwater observations needed for optimization.")
            return
        endif

        ! Adjust opti values
        do i = 1, self%watershed_tree%nwatershed
            if(watersheds(i)%gw%storage%regression .and. &
                (watersheds(i)%gw%storage%coefficient%opti)) then
                watersheds(i)%gw%storage%opti_regression = .true.
                watersheds(i)%gw%storage%coefficient%opti = .false.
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

        if (.not. allocated(self%inputc%temperature%data)) then
            watersheds%snow%correction%temperature%opti = .false.
            watersheds%snow%correction%evaporation%opti = .false.
            watersheds%snow%correction%rainfall_melting%opti = .false.
            watersheds%snow%degree_day%coefficient%opti = .false.
            watersheds%snow%degree_day%temperature%opti = .false.
            watersheds%snow%max_retention%opti = .false.
            watersheds%snow%soil_melting%opti = .false.
        endif

        end associate
    end subroutine

    subroutine check_opti_date(self, date, iopti)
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
        type(error_type), allocatable, intent(out) :: error

        integer :: i
        integer :: id

        id = par%sameas
        if (id /= 0) then
            do i = 1, self%watershed_tree%nwatershed
                if (self%watershed_tree%watersheds(i)%id_watershed == id) then
                    if (ires > size(self%watershed_tree%watersheds(i)%gw%res)) then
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

    subroutine set_opti_metrics(self)
        class(opti_simulation), intent(inout) :: self

        call self%compute_metrics( &
            self%outputc%metrics_opti_river, self%outputc%metrics_opti_gw, &
            istart=self%iopti_start, iend=self%iopti_end, lopti=.true. &
        )
    end subroutine
    
    subroutine run_opti(self, init_states, istart, iend)
        class(opti_simulation), intent(inout) :: self
        type(states_collection), intent(in) :: init_states
        integer, intent(in) :: istart
        integer, intent(in) :: iend

        integer :: k

        self%mask = .false.

        self%done = .false.

        ! Initialisation of states
        call self%set_states(init_states, istart)

        ! Initialization and corrections of inputs
        call self%init_parameters(istart, iend)

        ! Strahler loop
        call self%run_strahler(istart, iend)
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
            nconc => self%watershed_tree%nmax_conc, &
            nprop => self%watershed_tree%nmax_prop &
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

        do i = istart, iend
            ! Update outlet riverflow
            if (watershed%is_confluence) then
                ! No delay
                flow_out = sum(self%flow(i, watershed%iupstream))
            else
                flow_loc = self%area(ibas) * 1e+3 * oc%riverflow_local%data(i, ibas) / self%deltat! mm/dt => m3/s and km2 => m2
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

        associate( &
            watersheds => self%watershed_tree%watersheds, &
            dt => self%deltat, &
            oc => self%outputc &
        )

        ipos_area = 0
        ipos_pump_coef = 0
        ipos_min_flow = 0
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
                watersheds(ibas)%river%area%value * 1e+3 * tmp / real(dt) ! mm/dt => m3/s and km2 => m2
        endif

        if (allocated(self%riverpumping%data)) then
            tmp = pack( &
                    self%riverpumping%data( &
                        self%iopti_start:self%iopti_end, ibas &
                    ), y(self%iopti_start:self%iopti_end) /= nodata &
                )
            if (ipos_pump_coef > 0) then
                ridge%x(ipos_pump_coef)%value = tmp
            else
            ! If no coefficient optimization, remove the contribution
                ridge%y%value = ridge%y%value - watersheds(ibas)%pumping%river%coefficient%value * tmp
            endif
        endif

        if (ipos_min_flow > 0) then
            ridge%x(ipos_min_flow)%value = [(1, i=1, m)]
        else
            ridge%y%value = ridge%y%value - watersheds(ibas)%river%minimum_riverflow%value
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

        if (watersheds(ibas)%river%area%opti) then
            watersheds(ibas)%river%area%value = ridge%s(ipos_area)  * 1e-3 * real(dt) ! m3/mm to km2
        endif
        if (watersheds(ibas)%river%minimum_riverflow%opti) then
            watersheds(ibas)%river%minimum_riverflow%value = max(ridge%s(ipos_min_flow), 0.)
        endif
        if (watersheds(ibas)%pumping%river%coefficient%opti) then
            watersheds(ibas)%pumping%river%coefficient%value = ridge%s(ipos_pump_coef)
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
        integer :: i
        integer :: ipos_storage
        integer :: ipos_base_level
        integer :: ipos_pump_coef
        real :: r

        associate( &
            watersheds => self%watershed_tree%watersheds, &
            nres => self%watershed_tree%watersheds(ibas)%gw%observed_reservoir, &
            oc => self%outputc &
        )

        ipos_storage = 0
        ipos_base_level = 0
        ipos_pump_coef = 0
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
                / watersheds(ibas)%gw%storage%coefficient%value
        endif

        ! Pumping
        if (allocated(self%groundwaterpumping%data)) then
            tmp = pack( &
                self%groundwaterpumping%data( &
                    self%iopti_start:self%iopti_end, ibas &
                ), y(self%iopti_start:self%iopti_end) /= nodata &
            )

            if (ipos_pump_coef > 0) then
                ridge%x(ipos_pump_coef)%value = tmp
            else
                ridge%y%value = ridge%y%value - &
                    tmp * watersheds(ibas)%pumping%gw%coefficient%value
            endif
        endif

        if (ipos_base_level > 0) then
            ridge%x(ipos_base_level)%value = [(1, i=1, m)]
        else
            ridge%y%value = ridge%y%value - watersheds(ibas)%gw%base_level%value
        endif

        if ((ipos_storage == 0) .and. (ipos_pump_coef == 0) .and. (ipos_base_level > 0)) then
            ridge%s(ipos_base_level) = sum(ridge%y%value) / size(ridge%y%value)
        else
            call ridge%standardize()

            if (.not. all(ridge%x%std == 0)) then
                ! Not possible if infinite slope
                if ( (ipos_storage > 0) .and. (ipos_pump_coef > 0)) then
                    ! AX + BX + C or AX + BX
                    call ridge%k_fold_cross_validation(r)
                else if ((ipos_storage > 0) .or. (ipos_pump_coef > 0)) then
                    ! AX + B or AX
                    call ridge%quasi_newton_ridge(0., 0., 0, r)
                endif
            endif
            call ridge%destandardize()
        endif

        if (watersheds(ibas)%gw%base_level%opti) then
            watersheds(ibas)%gw%base_level%value = ridge%s(ipos_base_level)
        endif
        if (watersheds(ibas)%gw%storage%opti_regression) then
            watersheds(ibas)%gw%storage%coefficient%value = 1. / (1000 * ridge%s(ipos_storage)) * 100
        endif
        if (watersheds(ibas)%pumping%gw%coefficient%opti) then
            watersheds(ibas)%pumping%gw%coefficient%value = ridge%s(ipos_pump_coef)
        endif

        end associate
    end subroutine
end module mod_opti_simulation