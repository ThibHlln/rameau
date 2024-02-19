module mod_forecast_simulation
    use mod_simulation
    use mod_opti_simulation
    use mod_forecast_output_collection
    use mod_forecast_settings
    use mod_states
    use mod_ensemble_kalman_filter
    use mod_abstract_input_output
    use kind_parameter, only: i8
    use random
    use mod_ridge_regression, only: cholesky_decomposition

    implicit none

    integer(kind=i8), private :: ii

    type, extends(opti_simulation) :: forecast_simulation
        type(forecast_output_collection) :: fcast_outputc
        type(forecast_settings) :: fcast
    contains
        procedure, private :: process_obs
        procedure, private :: get_obs_dim
        procedure, private :: open_obs
        procedure, private :: open_obs_model
        procedure, private :: process_local_state
        procedure, private :: get_local_state_dim
        procedure, private :: open_local_state
        procedure, private :: check_limit_states
        procedure, private :: compute_covariance
    end type

contains

    subroutine process_obs(self, istep, ibas, obs, iekf_start, n, imode, o)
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
        class(forecast_simulation), intent(inout) :: self
        integer, intent(in) :: istep
        integer, intent(in) :: ibas
        integer, intent(out) :: n

        n = 0

        associate(ekf => self%watershed_tree%watersheds(ibas)%forecast)
        call self%process_obs( &
            istep, ibas, self%inputc%riverobs, &
            ekf%river%ikalman_start, n &
        )
        call self%process_obs( &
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
        call self%process_obs( &
            istep, ibas, self%inputc%riverobs, &
            ekf%river%ikalman_start, n, mode, &
            obs &
        )
        call self%process_obs( &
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
                call self%process_obs( &
                    istep, ibas, self%outputc%riverflow, &
                    ekf%river%ikalman_start, n, mode, &
                    obs &
                )
            endif
        endif
        if (allocated(self%inputc%groundwaterobs%data)) then
            if (self%inputc%groundwaterobs%data(istep, ibas) /= self%inputc%groundwaterobs%nodata) then
                call self%process_obs( &
                    istep, ibas, self%outputc%watertable, &
                    ekf%groundwater%ikalman_start, n, mode, &
                    obs &
                )
            endif
        endif
        end associate
    end subroutine

    subroutine process_local_state(self, cond, n, imode, s, val)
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

    subroutine get_local_state_dim(self, ibas, ndelay, n)
        ! Get dimension of observation vector
        class(forecast_simulation), intent(inout) :: self
        integer, intent(in) :: ibas
        integer, intent(in) :: ndelay
        integer, intent(out) :: n

        integer :: i, j
        logical :: cond

        associate(watershed => self%watershed_tree%watersheds(ibas))

        n = 0

        do i = 1, ndelay
            cond = watershed%thornthwaite%capacity%value > 0
            call self%process_local_state(cond, n)

            cond = watershed%edijatno%capacity%value > 0
            call self%process_local_state(cond, n)

            cond = watershed%transfer%runoffseepage%value > 0
            call self%process_local_state(cond, n)

            cond = allocated(self%inputc%temperature%data)
            call self%process_local_state(cond, n)
            call self%process_local_state(cond, n)

            if (allocated(watershed%gw%res)) then
                do j = 1, size(watershed%gw%res)
                    cond = allocated(watershed%gw%res(j)%halflife%value)
                    call self%process_local_state(cond, n)
                enddo
            endif
        enddo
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
        call self%process_local_state(cond, n, mode, s, &
            watershed%thornthwaite%sw)

        cond = watershed%edijatno%capacity%value > 0
        call self%process_local_state(cond, n, mode, s, &
            watershed%edijatno%sw)

        cond = watershed%transfer%runoffseepage%value > 0
        call self%process_local_state(cond, n, mode, s, &
            watershed%transfer%h)

        cond = allocated(self%inputc%temperature%data)
        call self%process_local_state(cond, n, mode, s, &
            watershed%snow%h)
        call self%process_local_state(cond, n, mode, s, &
            watershed%snow%r)

        if (allocated(watershed%gw%res)) then
            do i = 1, size(watershed%gw%res)
                cond = allocated(watershed%gw%res(i)%halflife%value)
                call self%process_local_state(cond, n, mode, s, &
                    watershed%gw%res(i)%h)
            enddo
        endif

        end associate
    end subroutine

    subroutine check_limit_states(self, ibas, estates)
        class(forecast_simulation), intent(inout) :: self
        integer, intent(in) :: ibas
        real, intent(inout) :: estates(:, :)

        integer :: n
        real :: p
        
        n = 0

        p = self%watershed_tree%watersheds(ibas)%thornthwaite%capacity%value
        if (p > 0) then
            n = n + 1
            estates(:, n) = min(max(estates(:, n), 0.0), p)
        endif

        p = self%watershed_tree%watersheds(ibas)%edijatno%capacity%value
        if (p > 0) then
            n = n + 1
            estates(:, n) = min(max(estates(:, n), 0.0), p)
        endif
    end subroutine

    subroutine compute_covariance(self, istart, iend, ibas, nstate, cov)
        class(forecast_simulation), intent(inout) :: self
        integer, intent(in) :: istart
        integer, intent(in) :: iend
        integer, intent(in) :: ibas
        integer, intent(in) :: nstate
        real, allocatable, intent(out) :: cov(:, :)

        real, allocatable :: cstates(:, :)
        real, allocatable :: cstates_cycles(:, :)

        integer :: i, j, k
        integer :: n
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
        allocate(cov(nstate, nstate))
        cov = 0.0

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

        ! Mean
        do i = 1, nstate
            cstates(:, i) = cstates(:, i) - sum(cstates(:, i)) / ndates
        enddo

        ! Covariances
        ! Diagonal termes
        do j = 1, nstate
            do k = 1, nstate
                cov(j, k) = sum((cstates(:, j) * cstates(:, k))) / (ndates - 1)
            enddo
        enddo
        end associate
    end subroutine

    subroutine local_run_kalman(self, istart, iend, ibas)
        class(simulation), intent(inout) :: self
        integer, intent(in) :: istart
        integer, intent(in) :: iend
        integer, intent(in) :: ibas

        integer :: i, j, k, k1, k2
        integer :: istep
        integer :: ndelay
        integer :: nobs_dim
        integer :: nens
        type(ensemble_kalman_filter) :: ekf
        integer :: nstate, nstate2
        integer(kind=i8) :: istart_ekf

        real, allocatable :: cov(:, :)
        real, allocatable :: cov_obs(:, :)
        real, allocatable :: estates(:, :)
        real, allocatable :: estates_anom(:, :)
        real, allocatable :: estates_mean(:)
        real, allocatable :: eobs(:, :)
        real, allocatable :: eobs_mean(:)
        real, allocatable :: dx(:)
        real, allocatable :: du(:)
        real, allocatable :: init_h(:)
        real, allocatable :: obs(:)
        real, allocatable :: obs2(:)

        associate( &
            watershed => self%watershed_tree%watersheds(ibas), &
            conc => self%watershed_tree%watersheds(ibas)%river%concentration, &
            oc => self%outputc &
        )
        self%flow_local = 0.0

        ! Number of time step for smoother
        ndelay = conc%iceiling - conc%ifloor + 1

        ! Ensemble size
        nens = 200

        select type(self)
        class is (forecast_simulation)
            ! Get dimension of states vector
            call self%get_local_state_dim(ibas, ndelay, nstate)

            call self%compute_covariance(istart, &
                self%inputc%rainfall%ntimestep, ibas, nstate, cov)

            ! Size of states to update
            nstate2 = nstate * ndelay

            allocate(estates(nens, nstate2))
            allocate(estates_anom(nens, nstate2))
            allocate(estates_mean(nstate2))
            allocate(dx(nstate))

            istart_ekf = min( &
                watershed%forecast%river%ikalman_start, &
                watershed%forecast%groundwater%ikalman_start &
            )

            ! i : loop over Qobs time step
            do i = 1 + conc%iceiling, iend
                ! istep : loop mm reservoirs
                istep = i - conc%iceiling

                ! Initiliazation of reservoirs
                ! Delay istart_ekf according to concentration time
                if ((istep >= max(istart_ekf - conc%iceiling, 1)) .and. &
                    (istep >= istart)) then
                    if (.not. allocated(init_h)) then
                        allocate(init_h(nstate))
                        ! Get init from istep
                        call self%open_local_state(ibas, init_h, 1)
                        ! Init ensemble states
                        do j = 1, nens
                            do k = 1, ndelay
                                k1 = 1 + (k - 1) * nstate2 / ndelay
                                k2 = k * nstate2 / ndelay
                                estates(j, k1:k2) = init_h
                            enddo
                        enddo
                    else
                        call self%open_local_state(ibas, init_h, 1)
                    endif

                    call self%get_obs_dim(i, ibas, nobs_dim)

                    if (nobs_dim > 0) then
                        if (allocated(eobs)) deallocate(eobs)
                        allocate(eobs(nens, nobs_dim))
                        if (allocated(eobs_mean)) deallocate(eobs_mean)
                        allocate(eobs_mean(nobs_dim))
                    endif

                    ! Generate forecast ensemble states
                    do j = 1, nens
                        ! Perturbation of previous state
                        ! Perturb only if observation available
                        if (nobs_dim > 0) then
                            do k = 1, ndelay
                                call perturb_states(nstate, 0.01 * cov, dx)
                                k1 = 1 + (k - 1) * nstate2 / ndelay
                                k2 = k * nstate2 / ndelay
                                estates(j, k1:k2) = estates(j, k1:k2) + dx
                            enddo
                        endif
                        ! Check limit states
                        estates = max(estates, 0.0)
                        do k = 1, ndelay
                            k1 = 1 + (k - 1) * nstate2 / ndelay
                            k2 = k * nstate2 / ndelay
                            call self%check_limit_states(ibas, estates(:, k1:k2))
                        enddo

                        ! Set states to model
                        k1 = nstate2 / ndelay
                        call self%open_local_state(ibas, estates(j, 1:k1), 2) 

                        ! Smooth forecast estimate
                        do k = 1, ndelay
                            k1 = 1 + (k - 1) * nstate2 / ndelay
                            k2 = k * nstate2 / ndelay
                            call self%production_function(istep + (k - 1), ibas)
                            call self%transfer_function(istep + (k - 1), ibas)
                            if (k < ndelay) then
                                call self%local_riverflow_sum(istep + (k - 1), ibas) ! mm
                            endif
                            call self%open_local_state(ibas, estates(j, k1:k2), 1) 
                        enddo
                        call self%convert_to_model_obs(i, ibas)
                        ! Get forecast states
                        if (nobs_dim > 0) then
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
                        call ekf%allocate_model(nstate2, nobs_dim)

                        estates_mean = sum(estates, dim=1) / nens
                        do j = 1, nens
                            estates_anom(j, :) = estates(j, :) - estates_mean
                        enddo

                        ! Get observations
                        call self%open_obs(i, ibas, obs, 1)

                        ! Error observations
                        ekf%e_observation(1, 1) = (0.1 * obs(1)) **2

                        ! Forecast error
                        call ekf%error_forecast(estates, eobs)

                        ! Compute K
                        call ekf%compute_k()

                        ! Compue Ktilde
                        call ekf%compute_k_tilde()

                        ! Analysis
                        eobs_mean = sum(eobs, dim=1) / nens
                        do j = 1, nens
                            ! Perturbation of observations
                            call ekf%analysis_transform(eobs(j, :) - eobs_mean, estates_anom(j, :))
                        enddo

                        call ekf%analysis(obs, eobs_mean, estates_mean)

                        do j = 1, nens
                            estates(j, :) = estates_mean + estates_anom(j, :)
                        enddo

                        ! Update state
                        k1 = 1 
                        k2 = nstate2 / ndelay
                        init_h = sum(estates(:, k1:k2), dim=1) / nens

                        call self%open_local_state(ibas, init_h, 2) 
                        do k = 1, ndelay
                            call self%production_function(istep + (k - 1), ibas)
                            call self%transfer_function(istep + (k - 1), ibas)
                            if (k < ndelay) then
                                call self%local_riverflow_sum(istep + (k - 1), ibas) ! mm
                            endif
                        enddo
                        call self%convert_to_model_obs(i, ibas)
                        call self%open_local_state(ibas, init_h, 2) 
                    else
                        ! normal run
                        call self%open_local_state(ibas, init_h, 2) 
                        call self%production_function(istep, ibas)
                        call self%transfer_function(istep, ibas)
                        call self%convert_to_model_obs(istep, ibas)
                    endif
                else
                    if (istep >= istart) then
                        call self%production_function(istep, ibas)
                        call self%transfer_function(istep, ibas)
                    endif
                    call self%convert_to_model_obs(istep, ibas)
                endif
            enddo
        end select

        end associate
    end subroutine
end module