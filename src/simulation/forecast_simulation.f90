module mod_forecast_simulation
    use mod_simulation
    use mod_opti_simulation
    use mod_forecast_output_collection
    use mod_forecast_settings
    use mod_states
    use mod_extended_kalman_filter
    use mod_abstract_input_output
    use kind_parameter, only: i8
    use random
    use mod_ridge_regression, only: cholesky_decomposition

    implicit none

    integer(kind=i8), private :: ii
    integer, private, allocatable :: yearday(:)

    type, extends(opti_simulation) :: forecast_simulation
        type(forecast_output_collection) :: fcast_outputc
        type(forecast_settings) :: fcast
    contains
        !procedure, private :: tangent_linear_model
        procedure, private :: treat_obs
        procedure, private :: get_obs_dim
        procedure, private :: open_obs
        procedure, private :: open_obs_model
        procedure, private :: treat_local_state
        procedure, private :: get_local_state_dim
        procedure, private :: open_local_state
        procedure, private :: compute_covariance
    end type

contains

    subroutine treat_obs(self, istep, ibas, obs, iekf_start, n, imode, o)
        class(forecast_simulation), intent(inout) :: self
        class(abstract_input_output), intent(inout) :: obs
        integer, intent(in) :: istep
        integer, intent(in) :: ibas
        integer(i8), intent(in) :: iekf_start
        integer, intent(inout) :: n
        integer, optional, intent(in) :: imode
        real, optional, intent(inout) :: o(:)

        integer :: mode

        if (present(imode)) then
            mode = imode
        else
            mode = 0
        endif

        if (allocated(obs%data) .and. (iekf_start /= huge(ii))) then
            if (obs%data(istep, ibas) /= obs%nodata) then
                n = n + 1
                if (mode == 0) then
                    return
                else if (mode == 1) then
                    o(n) = obs%data(istep, ibas)
                else 
                    obs%data(istep, ibas) = o(n)
                endif
            endif
        endif
    end subroutine

    subroutine get_obs_dim(self, istep, ibas, n)
        ! Get dimension of observation vector
        class(forecast_simulation), intent(inout) :: self
        integer, intent(in) :: istep
        integer, intent(in) :: ibas
        integer, intent(out) :: n

        n = 0

        associate(ekf => self%watershed_tree%watersheds(ibas)%forecast)
        call self%treat_obs( &
            istep, ibas, self%inputc%riverobs, &
            ekf%river%ikalman_start, n &
        )
        call self%treat_obs( &
            istep, ibas, self%inputc%groundwaterobs, &
            ekf%groundwater%ikalman_start, n &
        )
        end associate
    end subroutine

    subroutine open_obs(self, istep, ibas, obs, mode)
        class(forecast_simulation), intent(inout) :: self
        integer, intent(in) :: istep, ibas
        real, intent(inout) :: obs(:)
        integer, intent(in) :: mode

        integer :: n

        n = 0

        associate(ekf => self%watershed_tree%watersheds(ibas)%forecast)
        call self%treat_obs( &
            istep, ibas, self%inputc%riverobs, &
            ekf%river%ikalman_start, n, mode, &
            obs &
        )
        call self%treat_obs( &
            istep, ibas, self%inputc%groundwaterobs, &
            ekf%groundwater%ikalman_start, n, mode, &
            obs &
        )
        end associate
    end subroutine

    subroutine open_obs_model(self, istep, ibas, obs, mode)
        class(forecast_simulation), intent(inout) :: self
        integer, intent(in) :: istep, ibas
        real, intent(inout) :: obs(:)
        integer, intent(in) :: mode

        integer :: n

        n = 0

        associate(ekf => self%watershed_tree%watersheds(ibas)%forecast)


        if (allocated(self%inputc%riverobs%data)) then
            if (self%inputc%riverobs%data(istep, ibas) /= self%inputc%riverobs%nodata) then
                call self%treat_obs( &
                    istep, ibas, self%outputc%riverflow, &
                    ekf%river%ikalman_start, n, mode, &
                    obs &
                )
            endif
        endif
        if (allocated(self%inputc%groundwaterobs%data)) then
            if (self%inputc%groundwaterobs%data(istep, ibas) /= self%inputc%groundwaterobs%nodata) then
                call self%treat_obs( &
                    istep, ibas, self%outputc%watertable, &
                    ekf%groundwater%ikalman_start, n, mode, &
                    obs &
                )
            endif
        endif
        end associate
    end subroutine

    subroutine treat_local_state(self, cond, n, imode, s, val)
        ! mode = 1 => get
        ! mode = 2 => set
        class(forecast_simulation), intent(inout) :: self
        logical, intent(in) :: cond
        integer, intent(inout) :: n
        integer, optional, intent(in) :: imode
        real, optional, intent(inout) :: s(:)
        real, optional, intent(inout) :: val

        integer :: mode

        if (present(imode)) then
            mode = imode
        else
            mode = 0
        endif

        if (cond) then
            n = n + 1
            if (mode == 0) then
                return
            else if (mode == 1) then
                s(n) = val
            else
                val = s(n)
            endif
        endif
    end subroutine

    subroutine get_local_state_dim(self, ibas, n)
        ! Get dimension of observation vector
        class(forecast_simulation), intent(inout) :: self
        integer, intent(in) :: ibas
        integer, intent(out) :: n

        integer :: i
        logical :: cond

        associate(watershed => self%watershed_tree%watersheds(ibas))

        n = 0

        cond = watershed%thornthwaite%capacity%value > 0
        call self%treat_local_state(cond, n)

        cond = watershed%edijatno%capacity%value > 0
        call self%treat_local_state(cond, n)

        cond = watershed%transfer%runoffseepage%value > 0
        call self%treat_local_state(cond, n)

        cond = allocated(self%inputc%temperature%data)
        call self%treat_local_state(cond, n)
        call self%treat_local_state(cond, n)

        if (allocated(watershed%gw%res)) then
            do i = 1, size(watershed%gw%res)
                cond = allocated(watershed%gw%res(i)%halflife%value)
                call self%treat_local_state(cond, n)
            enddo
        endif
        end associate
    end subroutine

    subroutine open_local_state(self, ibas, s, mode)
        class(forecast_simulation), intent(inout) :: self
        integer, intent(in) :: ibas
        real, intent(out) :: s(:)
        integer, intent(in) :: mode

        integer :: i
        integer :: n
        logical :: cond

        associate(watershed => self%watershed_tree%watersheds(ibas))

        n = 0

        cond = watershed%thornthwaite%capacity%value > 0
        call self%treat_local_state(cond, n, mode, s, &
            watershed%thornthwaite%sw)

        cond = watershed%edijatno%capacity%value > 0
        call self%treat_local_state(cond, n, mode, s, &
            watershed%edijatno%sw)

        cond = watershed%transfer%runoffseepage%value > 0
        call self%treat_local_state(cond, n, mode, s, &
            watershed%transfer%h)

        cond = allocated(self%inputc%temperature%data)
        call self%treat_local_state(cond, n, mode, s, &
            watershed%snow%h)
        call self%treat_local_state(cond, n, mode, s, &
            watershed%snow%r)

        if (allocated(watershed%gw%res)) then
            do i = 1, size(watershed%gw%res)
                cond = allocated(watershed%gw%res(i)%halflife%value)
                call self%treat_local_state(cond, n, mode, s, &
                    watershed%gw%res(i)%h)
            enddo
        endif

        end associate
    end subroutine

    subroutine compute_covariance(self, istart, iend, ibas, nstate, cov)
        class(forecast_simulation), intent(inout) :: self
        integer, intent(in) :: istart
        integer, intent(in) :: iend
        integer, intent(in) :: ibas
        integer, intent(in) :: nstate
        real, allocatable, intent(out) :: cov(:, :, :)

        real, allocatable :: cstates(:, :)
        real, allocatable :: cstates_cycles(:, :)

        integer :: i, j, k
        integer :: n
        integer, allocatable :: year_per_day(:)
        integer :: ndates

        real, allocatable :: s(:)

        allocate(s(nstate))

        ! Run local run between istart and iend
        call self%open_local_state(ibas, s, 1) ! Get

        self%local_run => local_run_standard
        call self%local_run(istart, iend, ibas)
        self%local_run => local_run_kalman

        call self%open_local_state(ibas, s, 2) ! Set

        ! Init and allocate
        n = 0
        ndates = iend - istart + 1

        allocate(cstates(ndates, nstate))
        cstates = 0.0
        allocate(cstates_cycles(365, nstate))
        cstates_cycles = 0.0
        allocate(cov(365, nstate, nstate))
        cov = 0.0

        ! Define dates informations
        allocate(year_per_day(365))
        year_per_day = 0
        allocate(yearday(ndates))

        do i = 1, ndates
            yearday(i) = self%outputc%dates(i + istart - 1)%yearday()
            if (yearday(i) <= 365) then
                year_per_day(yearday(i)) = year_per_day(yearday(i)) + 1
            endif
        enddo

        associate(watershed => self%watershed_tree%watersheds(ibas))
        
        if (watershed%thornthwaite%capacity%value > 0) then
            n = n + 1
            cstates(:, n) = self%outputc%h_thorn%data(istart:iend, ibas)
        endif

        if (watershed%edijatno%capacity%value > 0) then
            n = n + 1
            cstates(:, n) = self%outputc%h_prog%data(istart:iend, ibas)
        endif

        if (watershed%transfer%runoffseepage%value > 0) then
            n = n + 1
            cstates(:, n) = self%outputc%h_soil%data(istart:iend, ibas)
        endif

        if (allocated(self%inputc%temperature%data)) then
            n = n + 1
            cstates(:, n) = self%outputc%h_snow%data(istart:iend, ibas)
            n = n + 1
            cstates(:, n) = self%outputc%r_snow%data(istart:iend, ibas)
        endif

        if (allocated(watershed%gw%res)) then
            do i = 1, size(watershed%gw%res)
                n = n + 1
                cstates(:, n) = self%outputc%gw_state(i)%data(istart:iend, ibas)
            enddo
        endif

        do i = 1, ndates
            do j = 1, nstate
                if (yearday(i) <= 365) then
                    cstates_cycles(yearday(i), j) = cstates_cycles(yearday(i), j) &
                        + cstates(i, j)
                endif
            enddo
        enddo

        ! Annual cycle
        do i = 1, nstate
            cstates_cycles(:, i) = cstates_cycles(:, i) / year_per_day
        enddo

        ! Anomalies
        do i = 1, ndates
            do j = 1, nstate
                if (yearday(i) <= 365) then
                    cstates(i, j) = cstates(i, j) - cstates_cycles(yearday(i), j)
                else
                    cstates(i, j) = cstates(i, j) - cstates_cycles(365, j)
                endif
            enddo
        enddo

        ! Covariances
        ! Diagonal termes
        do i = 1, 365
            do j = 1, nstate
                do k = 1, nstate
                    cov(i, j, k) = sum( &
                        (cstates(:, j) * cstates(:, k)), &
                        mask=yearday == i &
                    ) / year_per_day(i)
                enddo
            enddo
        enddo
        end associate
    end subroutine

    subroutine local_run_kalman(self, istart, iend, ibas)
        class(simulation), intent(inout) :: self
        integer, intent(in) :: istart
        integer, intent(in) :: iend
        integer, intent(in) :: ibas

        integer :: i, j
        integer :: nobs_dim
        integer :: nens
        type(extended_kalman_filter) :: ekf
        integer :: nstate
        integer(kind=i8) :: istart_ekf

        real, allocatable :: cov(:, :, :)
        real, allocatable :: cov_obs(:, :)
        real, allocatable :: estates(:, :)
        real, allocatable :: eobs(:, :)
        real, allocatable :: dx(:)
        real, allocatable :: du(:)
        real, allocatable :: init_h(:)
        real, allocatable :: obs(:)
        real, allocatable :: obs2(:)

        associate( &
            watershed => self%watershed_tree%watersheds(ibas), &
            oc => self%outputc &
        )
        self%flow_local = 0.0

        nens = 500

        select type(self)
        class is (forecast_simulation)
            ! Get dimension of states vector
            call self%get_local_state_dim(ibas, nstate)

            call self%compute_covariance(istart, &
                self%inputc%rainfall%ntimestep, ibas, nstate, cov)

            allocate(estates(nens, nstate))
            allocate(dx(nstate))

            istart_ekf = min( &
                watershed%forecast%river%ikalman_start, &
                watershed%forecast%groundwater%ikalman_start &
            )

            do i = 1, iend
                if ((i >= istart_ekf) .and. (i >= istart)) then
                    ! Initialization of trajectories
                    if (.not. allocated(init_h)) then
                        allocate(init_h(nstate))
                        call self%open_local_state(ibas, init_h, 1)
                        do j = 1, nens
                            estates(j, :) = init_h
                        enddo
                    else
                        call self%open_local_state(ibas, init_h, 1)
                    endif

                    call self%get_obs_dim(i, ibas, nobs_dim)

                    if (nobs_dim > 0) then
                        if (allocated(eobs)) deallocate(eobs)
                        allocate(eobs(nens, nobs_dim))
                    endif

                    ! Generate forecast ensemble states
                    do j = 1, nens
                        ! Perturbation of previous state
                        ! Perturb only if observation available
                        if (nobs_dim > 0) then
                            call perturb_states(nstate, 0.1*cov(yearday(i), :, :), dx)
                            estates(j, :) = estates(j, :) + dx
                        endif

                        ! Set states
                        call self%open_local_state(ibas, estates(j, :), 2) 
                        ! Forecast estimate
                        call self%production_function(i, ibas)
                        call self%transfer_function(i, ibas)
                        ! Get forecast states
                        call self%open_local_state(ibas, estates(j, :), 1) 
                        if (nobs_dim > 0) then
                            call self%convert_to_model_obs(i, ibas)
                            ! Get observation model equivalent
                            call self%open_obs_model(i, ibas, eobs(j, :), 1)
                        endif
                    enddo

                    if (nobs_dim > 0) then
                        ! Allocations
                        if (allocated(obs)) deallocate(obs)
                        allocate(obs(nobs_dim))
                        if (allocated(obs2)) deallocate(obs2)
                        allocate(obs2(nobs_dim))
                        if (allocated(du)) deallocate(du)
                        allocate(du(nobs_dim))
                        if (allocated(cov_obs)) deallocate(cov_obs)
                        allocate(cov_obs(nobs_dim, nobs_dim))
                        call ekf%allocate_model(nstate, nobs_dim)

                        ! Get observations
                        call self%open_obs(i, ibas, obs, 1)

                        ! Error observations
                        ekf%e_observation(1, 1) = (0.1 * obs(1)) **2

                        ! Forecast error
                        call ekf%error_forecast(estates, eobs)

                        ! Compute K
                        call ekf%compute_k()

                        ! Analysis
                        cov_obs(1, 1) = (0.1 * obs(1)) **2
                        do j = 1, nens
                            ! Perturbation of observations
                            !call perturb_states(nobs_dim, cov_obs, du)
                            obs2 = obs! + du
                            call ekf%analysis(obs2, eobs(j, :), estates(j, :))
                        enddo
                        ! Update state
                        init_h = sum(estates, dim=1) / nens
                        call self%open_local_state(ibas, init_h, 2) 
                        call self%production_function(i, ibas)
                        call self%transfer_function(i, ibas)
                        call self%convert_to_model_obs(i, ibas)
                        call self%open_local_state(ibas, init_h, 2) 
                    else
                        ! normal run
                        call self%open_local_state(ibas, init_h, 2) 
                        call self%production_function(i, ibas)
                        call self%transfer_function(i, ibas)
                        call self%convert_to_model_obs(i, ibas)
                    endif
                else
                    if (i >= istart) then
                        call self%production_function(i, ibas)
                        call self%transfer_function(i, ibas)
                    endif
                    call self%convert_to_model_obs(i, ibas)
                endif
            enddo
        end select

        end associate
    end subroutine

    !subroutine local_run_kalman_test(self, istart, iend, ibas)
    !    class(simulation), intent(inout) :: self
    !    integer, intent(in) :: istart
    !    integer, intent(in) :: iend
    !    integer, intent(in) :: ibas
    !    
    !    integer :: nobs_dim
    !    type(extended_kalman_filter) :: ekf
    !    integer :: nstate
    !    real, allocatable :: init_h(:)
    !    real, allocatable :: init_e(:, :)
    !    real, allocatable :: obs(:)
    !    real, allocatable :: obs_model(:)
    !    real, allocatable :: cov(:, :, :)

    !    integer :: i, j, k
    !    integer(kind=i8) :: istart_ekf

    !    associate( &
    !        watershed => self%watershed_tree%watersheds(ibas), &
    !        oc => self%outputc &
    !    )

    !    self%flow_local = 0.0

    !    select type(self)
    !    class is (forecast_simulation)
    !        ! Get dimension of states vector
    !        call self%get_local_state_dim(ibas, nstate)

    !        call self%compute_covariance(istart, self%inputc%rainfall%ntimestep, ibas, nstate, cov)

    !        allocate(init_h(nstate))

    !        istart_ekf = min( &
    !            watershed%forecast%river%ikalman_start, &
    !            watershed%forecast%groundwater%ikalman_start &
    !        )

    !        do i = 1, iend
    !            ! If available, analysis
    !            if ((i >= istart_ekf) .and. (i >= istart)) then
    !                if (.not. allocated(ekf%h_analysis)) then
    !                    ! Allocate ekf
    !                    call ekf%allocate_model(nstate)
    !                    ! Initialising extended kalman filter
    !                    call self%open_local_state(ibas, init_h, 1)
    !                    ekf%h_analysis = init_h
    !                    ekf%e_analysis = 0.0
    !                endif

    !                call self%get_obs_dim(i, ibas, nobs_dim)

    !                if (nobs_dim > 0) then
    !                    call ekf%allocate_obs(nobs_dim)
    !                endif

    !                ! Forecast => tangent linear model
    !                ! Modify riverflow, etc.
    !                call self%tangent_linear_model(i, ibas, ekf)

    !                ! Forecast error estimate (run linear model)
    !                if (yearday(i) <= 365) then
    !                     ekf%e_model = cov(yearday(i), :, :)
    !                else
    !                     ekf%e_model = cov(yearday(365), :, :)
    !                endif
    !                call ekf%error_forecast() ! set e_forecast

    !                ! Run non-linear model
    !                call self%production_function(i, ibas)
    !                call self%transfer_function(i, ibas)
    !                call self%convert_to_model_obs(i, ibas)

    !                ! Forecast estimate
    !                call self%open_local_state(ibas, ekf%h_forecast, 1) ! Get

    !                if (nobs_dim > 0) then
    !                    ! Observation available
    !                    if (allocated(obs)) deallocate(obs)
    !                    allocate(obs(nobs_dim))
    !                    if (allocated(obs_model)) deallocate(obs_model)
    !                    allocate(obs_model(nobs_dim))
    !                
    !                    ! Get observations
    !                    call self%open_obs(i, ibas, obs, 1)
    !                    ekf%e_observation(1, 1) = (0.1 * obs(1)) **2

    !                    ! Get model observations
    !                    call self%open_obs_model(i, ibas, obs_model, 1)

    !                    ! Analysis h_analysis and e_analysis
    !                    call ekf%analysis(obs, obs_model) 

    !                    ! Get H(h_analysis) => convert_to_model_obs
    !                    call self%open_local_state(ibas, ekf%h_analysis, 2) ! Set
    !                    call self%production_function(i, ibas)
    !                    call self%transfer_function(i, ibas)
    !                    call self%convert_to_model_obs(i, ibas)

    !                    ! Set h_analysis for next step
    !                    call self%open_local_state(ibas, ekf%h_analysis, 2) ! Set
    !                else
    !                    ekf%h_analysis = ekf%h_forecast
    !                    ekf%e_analysis = ekf%e_forecast
    !                endif
    !            else
    !                if (i >= istart) then
    !                    call self%production_function(i, ibas)
    !                    call self%transfer_function(i, ibas)
    !                endif
    !                call self%convert_to_model_obs(i, ibas)
    !            endif
    !        enddo
    !    end select
    !    end associate
    !end subroutine

    !subroutine tangent_linear_model(self, istep, ibas, ekf)
    !    class(forecast_simulation), intent(inout) :: self
    !    integer, intent(in) :: istep
    !    integer, intent(in) :: ibas
    !    type(extended_kalman_filter), intent(inout) :: ekf

    !    integer :: i, j, k
    !    integer :: n
    !    integer :: nobs, nstate
    !    real :: d, r, r2

    !    real, allocatable :: states0(:)
    !    real, allocatable :: obs0(:)
    !    real, allocatable :: states1(:)
    !    real, allocatable :: obs1(:)
    !    real, allocatable :: states0_dx(:)
    !    real, allocatable :: states1_p(:)
    !    real, allocatable :: obs1_p(:)

    !    real, allocatable :: dx(:)

    !    nobs = 0
    !    if (allocated(ekf%e_observation)) then
    !        nobs = size(ekf%e_observation, dim=1)
    !    endif
    !    nstate = size(ekf%h_analysis)

    !    allocate(states0(nstate))
    !    allocate(states1(nstate))
    !    allocate(states0_dx(nstate))
    !    allocate(states1_p(nstate))
    !    allocate(dx(nstate))

    !    if (nobs > 0) then
    !        allocate(obs0(nobs))
    !        allocate(obs1(nobs))
    !        allocate(obs1_p(nobs))
    !    endif

    !    ! Save the states (x0)
    !    call self%open_local_state(ibas, states0, 1) ! Get x0
    !    if (nobs > 0) then
    !        call self%open_obs_model(istep, ibas, obs0, 1) ! Get Q(x0)
    !    endif

    !    ! Reference states and obs
    !    call self%production_function(istep, ibas)
    !    call self%transfer_function(istep, ibas)
    !    call self%convert_to_model_obs(istep, ibas)
    !    call self%open_local_state(ibas, states1, 1) ! Get x1 = M(x0)
    !    if (nobs > 0) then
    !        call self%open_obs_model(istep, ibas, obs1, 1) ! Get Q(x1)
    !    endif

    !    ! Loop perturbation
    !    do i = 1, nstate
    !        dx = 0.0
    !        dx(i) = 1.0
    !        ! Reference state
    !        states0_dx = states0 + dx ! x0 + dx
    !        call self%open_local_state(ibas, states0_dx, 2) ! Set
    !        call self%production_function(istep, ibas)
    !        call self%transfer_function(istep, ibas)
    !        call self%convert_to_model_obs(istep, ibas)
    !        call self%open_local_state(ibas, states1_p, 1) ! Get x1' = M(x0 + dx)

    !        ! Compute the linear approximation of M (model)
    !        do j = 1, nstate
    !            ekf%m_lin(j, i) = (states1_p(j) - states1(j)) / dx(i)
    !        enddo

    !        ! Compute the linear approximation of H (observations)
    !        if (nobs > 0) then
    !            call self%open_obs_model(istep, ibas, obs1_p, 1) ! Get Q(x1')
    !            do j = 1, nobs
    !                ekf%h_lin(j, i) = (obs1_p(j) - obs1(j)) / dx(i)
    !            enddo
    !        endif
    !    enddo

    !    ! Set initial states
    !    !call self%open_local_state(ibas, states0, 2) ! Set x0
    !    !call self%production_function(istep, ibas)
    !    !call self%transfer_function(istep, ibas)
    !    !call self%convert_to_model_obs(istep, ibas)
    !    !call self%open_local_state(ibas, states1, 1) ! Get x1
    !    !call self%open_obs_model(istep, ibas, obs1, 1) ! Get Q(x1)'
    !    !dx = d
    !    !r = sum((states1 - matmul(ekf%m_lin, states0))** 2)
    !    !r2 = sum(obs1 - matmul(ekf%h_lin, states0))
    !    !states1_p = states1 - matmul(ekf%m_lin, states0)
    !    !do i =1, size(ekf%e_model, dim=1)
    !    !    ekf%e_model(i, i) = states1_p(i)**2
    !    !enddo
    !    !print*, r2
    !    !print*, states1_p**2
    !    !print*, d, r
    !    !write(1, *), d, r
    !    !print*, ekf%h_lin
    !    !print*, obs1
    !    !print*, obs1, matmul(ekf%h_lin, states0)
    !    !write(1, *) d, r
    !    !print*, "obs", istep, obs1 - obs0 + matmul(ekf%h_lin, dx)
    !    !print*, "state", istep, states1 - states0 + matmul(ekf%m_lin, dx)
    !    !print*, states_ref
    !    !print*, states1
    !    !print*, obs_save + matmul(ekf%h_lin, dx)
    !    call self%open_local_state(ibas, states0, 2) ! Set states save
    !end subroutine

end module