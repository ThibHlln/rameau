module mod_forecast_simulation
    use mod_opti_simulation
    use mod_forecast_output_collection
    use mod_forecast_settings
    use mod_states
    use mod_extended_kalman_filter
    use mod_abstract_input_output
    use kind_parameter, only: i8

    implicit none

    integer(kind=i8), private :: ii

    type, extends(opti_simulation) :: forecast_simulation
        type(forecast_output_collection) :: fcast_outputc
        type(forecast_settings) :: fcast
    contains
        procedure, private :: tangent_linear_model
        procedure, private :: treat_obs
        procedure, private :: get_obs_dim
        procedure, private :: open_obs
        procedure, private :: open_obs_model
        procedure, private :: treat_local_state
        procedure, private :: get_local_state_dim
        procedure, private :: open_local_state
        procedure, private :: forecast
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
        call self%treat_obs( &
            istep, ibas, self%outputc%riverflow, &
            ekf%river%ikalman_start, n, mode, &
            obs &
        )
        call self%treat_obs( &
            istep, ibas, self%outputc%watertable, &
            ekf%groundwater%ikalman_start, n, mode, &
            obs &
        )
        end associate
    end subroutine

    subroutine treat_local_state(self, cond, n, imode, s, val)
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

    subroutine local_run_kalman(self, istart, iend, ibas)
        class(simulation), intent(inout) :: self
        integer, intent(in) :: istart
        integer, intent(in) :: iend
        integer, intent(in) :: ibas
        
        integer :: nobs_dim
        type(extended_kalman_filter) :: ekf
        integer :: nstate
        real, allocatable :: init_h(:)
        real, allocatable :: init_e(:, :)
        real, allocatable :: obs(:)
        real, allocatable :: obs_model(:)

        integer :: i
        integer(kind=i8) :: istart_ekf
        integer :: ngw

        associate( &
            watershed => self%watershed_tree%watersheds(ibas), &
            oc => self%outputc &
        )

        self%flow_local = 0.0

        select type(self)
        class is (forecast_simulation)
            ! Get dimension of states vector
            call self%get_local_state_dim(ibas, nstate)

            allocate(init_h(nstate))
            init_h = 0.0

            allocate(init_e(nstate, nstate))
            init_e = 10.0

            istart_ekf = min( &
                watershed%forecast%river%ikalman_start, &
                watershed%forecast%groundwater%ikalman_start &
            )

            do i = 1, iend
                if (i >= istart) then
                    call self%production_function(i, ibas)
                    call self%transfer_function(i, ibas)
                endif

                call self%convert_to_model_obs(i, ibas)

                ! If available, analysis
                if ((i >= istart_ekf) .and. (i >= istart)) then
                    if (.not. allocated(ekf%h_analysis)) then
                        ! Allocate ekf
                        call ekf%allocate_model(nstate)
                        ! Initialising extended kalman filter
                        call self%open_local_state(ibas, init_h, 1)
                        ekf%h_analysis = init_h
                        ekf%e_analysis = init_e
                    endif

                    call self%get_obs_dim(i, ibas, nobs_dim)

                    if (nobs_dim > 0) then
                        ! Observation available
                        call ekf%allocate_obs(nobs_dim)
                        if (allocated(obs)) deallocate(obs)
                        allocate(obs(nobs_dim))
                        if (allocated(obs_model)) deallocate(obs_model)
                        allocate(obs_model(nobs_dim))
                    
                        ! Get observations
                        call self%open_obs(i, ibas, obs, 1)

                        ! Get model observations
                        call self%open_obs_model(i, ibas, obs_model, 1)
                    endif

                    ! Forecast => tangent linear model
                    ! Modify riverflow, etc.
                    call self%forecast(i, ibas, ekf)

                    if (nobs_dim > 0) then
                        ! Analysis
                        call ekf%analysis(obs, obs_model)
                    else
                        ekf%h_analysis = ekf%h_forecast
                        ekf%e_analysis = ekf%e_forecast
                    endif

                    ! Update states and update model observations
                    call self%open_local_state(ibas, ekf%h_analysis, 2) ! Set
                    call self%convert_to_model_obs(i, ibas)
                endif
            enddo
        end select
        end associate
    end subroutine

    subroutine forecast(self, istep, ibas, ekf)
        class(forecast_simulation), intent(inout) :: self
        integer, intent(in) :: istep
        integer, intent(in) :: ibas
        type(extended_kalman_filter), intent(inout) :: ekf

        ! Forecast estimate
        call self%open_local_state(ibas, ekf%h_forecast, 1) ! Get

        ! Linearized model (M) and observations (H)
        call self%tangent_linear_model(istep, ibas, ekf)

        ! Forecast error estimate
        call ekf%error_forecast()
        error stop
    end subroutine

    subroutine tangent_linear_model(self, istep, ibas, ekf)
        class(forecast_simulation), intent(inout) :: self
        integer, intent(in) :: istep
        integer, intent(in) :: ibas
        type(extended_kalman_filter), intent(inout) :: ekf

        integer :: i, j
        integer :: n
        integer :: nobs, nstate

        real, allocatable :: states_ref(:)
        real, allocatable :: states1(:)
        real, allocatable :: obs_ref(:)
        real, allocatable :: obs1(:)
        real, allocatable :: dx(:)

        nobs = size(ekf%e_observation, dim=1)
        nstate = size(ekf%h_analysis)

        ! Reference states
        allocate(states_ref(nstate))
        call self%open_local_state(ibas, states_ref, 1)

        ! References observations
        allocate(obs_ref(nobs))
        call self%open_obs(istep, ibas, obs_ref, 1) ! Get

        allocate(states1(nstate))
        allocate(obs1(nobs))

        ! Perturbation
        allocate(dx(nstate))

        ! Loop perturbation
        do i = 1, nstate
            dx = 0.0
            dx(i) = 1.0
            ! Perturb the states
            states1 = states_ref + dx
            call self%open_local_state(ibas, states1, 2) ! Set
            call self%production_function(istep, ibas)
            call self%transfer_function(istep, ibas)
            call self%open_local_state(ibas, states1, 1) ! Get

            ! Compute the linear approximation of M (model)
            do j = 1, nstate
                ekf%m_lin(j, i) = (states1(j) - states_ref(j)) / dx(i)
            enddo

            ! Compute the linear approximation of H (observations)
            call self%convert_to_model_obs(istep, ibas)
            call self%open_obs(istep, ibas, obs1, 1) ! Get

            do j = 1, nobs
                ekf%h_lin(j, i) = (obs1(j) - obs_ref(j)) / dx(i)
            enddo
        enddo
        call self%open_local_state(ibas, states_ref, 2) ! Set
        call self%production_function(istep, ibas)
        call self%transfer_function(istep, ibas)
        call self%open_local_state(ibas, states1, 1) ! Get
        call self%convert_to_model_obs(istep, ibas)
        call self%open_obs(istep, ibas, obs1, 1) ! Get
        print*, obs_ref
        print*, obs1
        dx = 1.0
        print*, matmul(ekf%h_lin, dx)
        print*, obs_ref + matmul(ekf%h_lin, dx)
        error stop
    end subroutine

end module