module mod_forecast_simulation
    use mod_simulation
    use mod_opti_simulation
    use mod_forecast_output_collection
    use mod_forecast_settings
    use mod_states
    use mod_ensemble_kalman_filter
    use mod_abstract_input_output
    use random
    use mod_ridge_regression, only: cholesky_decomposition
    use stdlib_kinds, only: i8 => int64

    implicit none

    integer(kind=i8), private :: ii
    !real, private, allocatable :: petp_save(:, :)

    type, extends(opti_simulation) :: forecast_simulation
        type(forecast_output_collection) :: fcast_outputc
        type(forecast_settings) :: fcast
    contains
        procedure, private :: process_obs
        procedure, private :: get_obs_dim
        procedure, private :: open_obs
        procedure, private :: open_obs_model
        procedure, private :: get_local_state_dim
        procedure, private :: open_local_state
        procedure, private :: check_limit_states
        procedure, private :: compute_covariance
        procedure, private :: convert_to_model_obs2
        procedure, private :: foreward_model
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

        if (istep <= self%iend) then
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
        endif
    end subroutine

    subroutine get_obs_dim(self, iq, ih, ibas, cond)
        class(forecast_simulation), intent(inout) :: self
        integer, intent(in) :: iq, ih
        integer, intent(in) :: ibas
        logical, intent(out) :: cond(:)

        integer :: ngw
        integer :: nriv

        nriv = 0
        ngw = 0
        cond = .false.

        associate(ekf => self%watershed_tree%watersheds(ibas)%forecast)
        call self%process_obs( &
            iq, ibas, self%inputc%riverobs, &
            ekf%river%ikalman_start, nriv &
        )
        if (nriv > 0) then
            cond(1) = .true.
        endif
        call self%process_obs( &
            ih, ibas, self%inputc%groundwaterobs, &
            ekf%groundwater%ikalman_start, ngw &
        )
        if (ngw > 0) then
            cond(2) = .true.
        endif
        end associate
    end subroutine

    subroutine open_obs(self, iq, ih, ibas, obs, mode)
        class(forecast_simulation), intent(inout) :: self
        integer, intent(in) :: iq, ih, ibas
        real, intent(inout) :: obs(:)
        integer, intent(in) :: mode

        integer :: n

        n = 0

        associate(ekf => self%watershed_tree%watersheds(ibas)%forecast)
        call self%process_obs( &
            iq, ibas, self%inputc%riverobs, &
            ekf%river%ikalman_start, n, mode, &
            obs &
        )
        call self%process_obs( &
            ih, ibas, self%inputc%groundwaterobs, &
            ekf%groundwater%ikalman_start, n, mode, &
            obs &
        )
        end associate
    end subroutine

    subroutine open_obs_model(self, iq, ih, ibas, obs, mode)
        class(forecast_simulation), intent(inout) :: self
        integer, intent(in) :: iq, ih, ibas
        real, intent(inout) :: obs(:)
        integer, intent(in) :: mode

        integer :: n

        n = 0

        associate(ekf => self%watershed_tree%watersheds(ibas)%forecast)


        if (allocated(self%inputc%riverobs%data)) then
            if (self%inputc%riverobs%data(iq, ibas) /= self%inputc%riverobs%nodata) then
                call self%process_obs( &
                    iq, ibas, self%outputc%riverflow, &
                    ekf%river%ikalman_start, n, mode, &
                    obs &
                )
            endif
        endif
        if (allocated(self%inputc%groundwaterobs%data)) then
            if (self%inputc%groundwaterobs%data(ih, ibas) /= self%inputc%groundwaterobs%nodata) then
                call self%process_obs( &
                    ih, ibas, self%outputc%watertable, &
                    ekf%groundwater%ikalman_start, n, mode, &
                    obs &
                )
            endif
        endif
        end associate
    end subroutine

    subroutine process_local_state(cond, n, imode, s, val)
        ! mode = 1 => get
        ! mode = 2 => set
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
        call process_local_state(cond, n)

        cond = watershed%edijatno%capacity%value > 0
        call process_local_state(cond, n)

        cond = watershed%transfer%runoffseepage%value > 0
        call process_local_state(cond, n)

        cond = allocated(self%inputc%temperature%data)
        call process_local_state(cond, n)
        call process_local_state(cond, n)

        if (allocated(watershed%gw%res)) then
            do i = 1, size(watershed%gw%res)
                cond = watershed%gw%res(i)%halflife%time%value > 0
                call process_local_state(cond, n)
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
        call process_local_state(cond, n, mode, s, &
            watershed%thornthwaite%sw)

        cond = watershed%edijatno%capacity%value > 0
        call process_local_state(cond, n, mode, s, &
            watershed%edijatno%sw)

        cond = watershed%transfer%runoffseepage%value > 0
        call process_local_state(cond, n, mode, s, &
            watershed%transfer%h)

        cond = allocated(self%inputc%temperature%data)
        call process_local_state(cond, n, mode, s, &
            watershed%snow%h)
        call process_local_state(cond, n, mode, s, &
            watershed%snow%r)

        if (allocated(watershed%gw%res)) then
            do i = 1, size(watershed%gw%res)
                cond = watershed%gw%res(i)%halflife%time%value > 0
                call process_local_state(cond, n, mode, s, &
                    watershed%gw%res(i)%h)
            enddo
        endif

        end associate
    end subroutine

    subroutine check_limit_states(self, ibas, estates)
        class(forecast_simulation), intent(inout) :: self
        integer, intent(in) :: ibas
        real, intent(inout) :: estates(:)

        integer :: n
        real :: p
        
        n = 0

        estates = max(estates, 0.0)

        p = self%watershed_tree%watersheds(ibas)%thornthwaite%capacity%value
        if (p > 0) then
            n = n + 1
            estates(n) = min(estates(n), p)
        endif

        p = self%watershed_tree%watersheds(ibas)%edijatno%capacity%value
        if (p > 0) then
            n = n + 1
            estates(n) = min(estates(n), p)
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

        integer :: i, j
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
                if (watershed%gw%res(i)%halflife%time%value > 0) then
                    n = n + 1
                    cstates(:, n) = self%outputc%gw_state(i)%data(istart:iend, ibas)
                endif
            enddo
        endif

        ! Mean
        do i = 1, nstate
            cstates(:, i) = cstates(:, i) - sum(cstates(:, i)) / ndates
        enddo

        ! Covariances
        ! Diagonal termes
        cov = 0.0
        do i = 1, nstate
            do j = 1, nstate
                cov(i, j) = sum((cstates(:, i) * cstates(:, j))) / (ndates - 1)
            enddo
        enddo

        cov = (0.1)**2 * cov

        end associate
    end subroutine

    subroutine convert_to_model_obs2(self, iq, ih, ibas)
        class(forecast_simulation), intent(inout) :: self
        integer, intent(in) :: iq, ih
        integer, intent(in) :: ibas

        associate( &
            watersheds => self%watershed_tree%watersheds, &
            oc => self%outputc &
        )

        if (iq <= self%iend) then
            oc%riverflow_local%data(iq, ibas) = &
                watersheds(ibas)%river%concentration%delayed_flow(self%flow_local, iq)
            call self%riverflow_sum(iq, ibas) ! Intantaneous m3/s
            oc%riverflow%data(iq, ibas) = oc%riverflow%data(iq, ibas) + &
                sum(self%delayed_data(iq, ibas))
        endif
        call self%watertable_simulation(ih, ibas)

        end associate
    end subroutine

!    subroutine perturb_meteo(self, ibas)
!        class(forecast_simulation), intent(inout) :: self
!        integer, intent(in) :: ibas
!
!        real :: phip
!        real :: epsilonp
!        real :: tau
!        real :: harvest
!        real, allocatable :: rho(:)
!        real, allocatable :: p(:)
!
!        allocate(rho(self%inputc%rainfall%ntimestep))
!        allocate(p(self%inputc%rainfall%ntimestep))
!        allocate(petp_save(self%inputc%rainfall%ntimestep, 2))
!
!        epsilonp = 0.65
!        tau = 1
!        rho = 1 - self%deltat / tau
!
!        ! White noise
!        call perturb_states(1, (\1\), )
!
!        ! Error initialization
!        call perturb_states()
!        
!        ! Evolution with time
!        call random_number(harvest)
!
!        up = 0.5 * erfc(s / sqrt(2))
!        phip = (1 - epsilonp) + 2 * up * epislonp
!
!        p = phip * self%inputc%rainfall(:, ibas)
!    end subroutine

    subroutine local_run_kalman(self, istart, iend, ibas)
        class(simulation), intent(inout) :: self
        integer, intent(in) :: istart
        integer, intent(in) :: iend
        integer, intent(in) :: ibas

        integer :: i, j, k
        integer :: k1, k2
        integer :: istep
        integer :: istep_k
        integer :: ndelay
        integer :: nobs_dim
        integer :: nens
        integer :: nobs_kalman
        type(ensemble_kalman_filter) :: ekf
        integer :: nstate, nstate2
        integer(kind=i8) :: istart_ekf
        logical, allocatable :: cond_ekf(:)
        logical :: cond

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
        self%flow_local(istart:iend) = 0.0
        self%iend = iend

        allocate(cond_ekf(2))

        ! Number of time step for smoother
        ndelay = conc%iceiling - conc%ifloor + 1

        ! Ensemble size
        nens = 100

        select type(self)
        class is (forecast_simulation)
            ! Get dimension of states vector
            call self%get_local_state_dim(ibas, nstate)

            call self%compute_covariance(istart, &
                self%inputc%rainfall%ntimestep, ibas, nstate, cov)

            ! Size of states to update
            nstate2 = nstate * ndelay

            allocate(estates(nens, nstate2))
            estates = 0.0
            allocate(estates_anom(nens, nstate2))
            allocate(estates_mean(nstate2))
            allocate(dx(nstate))

            nobs_kalman = 0
            if (watershed%forecast%river%ikalman_start /= huge(ii)) then
                nobs_kalman = nobs_kalman + 1
            endif
            if (watershed%forecast%groundwater%ikalman_start /= huge(ii)) then
                nobs_kalman = nobs_kalman + 1
            endif

            istart_ekf = min( &
                watershed%forecast%river%ikalman_start, &
                watershed%forecast%groundwater%ikalman_start &
            )

            ! i : loop over Qobs time step
            do i = istart + conc%iceiling, iend + conc%iceiling
                ! istep : loop mm reservoirs
                ! 1 <= istep <= iend = ntimestep
                istep = i - conc%iceiling

                if (i >= max(istart_ekf, 1 + conc%iceiling)) then
                    ! Initiliazation of reservoirs
                    if (.not. allocated(init_h)) then
                        allocate(init_h(nstate))
                        ! Get init from istep
                        call self%open_local_state(ibas, init_h, 1)
                        ! Init ensemble states
                        do j = 1, nens
                            estates(j, 1:nstate2/ndelay) = init_h
                        enddo
                    endif

                    call self%get_obs_dim(i, istep, ibas, cond_ekf)
                    nobs_dim = count(cond_ekf)

                    if (nobs_kalman > 1) then
                        if (watershed%forecast%variable == "watertable") then
                            cond = cond_ekf(2) ! priority to groundwater obs
                        else
                            cond = cond_ekf(1) ! priority to riverflow obs
                        endif
                    else
                        cond = nobs_dim == 1
                    endif
                    if (cond) then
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

                        if (allocated(eobs)) deallocate(eobs)
                        allocate(eobs(nens, nobs_dim))
                        if (allocated(eobs_mean)) deallocate(eobs_mean)
                        allocate(eobs_mean(nobs_dim))

                        ! Get observations
                        call self%open_obs(i, istep, ibas, obs, 1)

                        ! Error observations
                        if (nobs_dim == 1) then
                            if (cond_ekf(1)) then
                                ekf%e_observation = (0.1 * obs(1)) **2
                            else
                                ekf%e_observation = 0.01
                            endif
                        else
                            ekf%e_observation(1, 1) = (0.1 * obs(1)) **2
                            ekf%e_observation(2, 2) = 0.01
                        endif
                    endif

                    ! Generate forecast ensemble states
                    do j = 1, nens
                        k1 = nstate2 / ndelay
                        ! Perturbation of previous state
                        ! Perturb only if observation available
                        if (cond) then
                            call perturb_states(nstate, cov, dx)
                            estates(j, 1:k1) = estates(j, 1:k1) + dx
                            ! Check limit states after perturbations
                            call self%check_limit_states(ibas, estates(j, 1:k1))
                        endif

                        ! Set states to model
                        call self%open_local_state(ibas, estates(j, 1:k1), 2) 

                        ! Smooth forecast estimate
                        do k = 1, ndelay
                            istep_k = istep + (k - 1)
                            if (istep_k <= iend) then
                                k1 = 1 + (k - 1) * nstate2 / ndelay
                                k2 = k * nstate2 / ndelay
                                call self%production_function(istep + (k - 1), ibas)
                                call self%transfer_function(istep + (k - 1), ibas)
                                call self%local_riverflow_sum(istep + (k - 1), ibas) ! mm
                                ! Forecast states
                                call self%open_local_state(ibas, estates(j, k1:k2), 1)
                            endif
                        enddo
                        call self%convert_to_model_obs2(i, istep, ibas)
                        if (cond) then
                            ! Get observation model equivalent
                            call self%open_obs_model(i, istep, ibas, eobs(j, :), 1)
                        endif
                    enddo

                    if (cond) then
                        ! Forecast error
                        call ekf%error_forecast(estates, eobs)

                        ! Compute K
                        call ekf%compute_k()

                        ! Analysis
                        do j = 1, nens
                            call perturb_states(nobs_dim, ekf%e_observation, du)
                            obs2 = obs + du
                            call ekf%analysis(obs2, eobs(j, :), estates(j, :))
                            ! Check limit states after analysis
                            call self%check_limit_states(ibas, estates(j, :))
                        enddo
                    endif

                    ! Ensemble mean
                    init_h = sum(estates(:, 1:nstate2/ndelay), dim=1) / (nens - 1)
                    call self%open_local_state(ibas, init_h, 2) ! Set

                    ! Forward model converts states to model observations
                    call self%foreward_model(ndelay, i, istep, ibas)
                    
                    ! Finall reopen analysis states
                    call self%open_local_state(ibas, init_h, 2) ! Set
                else
                    call self%foreward_model(ndelay, i, istep, ibas)
                endif
            enddo
        end select

        end associate
    end subroutine

    subroutine foreward_model(self, ndelay, iq, istep, ibas)
        class(forecast_simulation), intent(inout) :: self
        integer, intent(in) :: ndelay
        integer, intent(in) :: iq
        integer, intent(in) :: istep
        integer, intent(in) :: ibas

        integer :: k
        integer :: istep_k

        do k = 1, ndelay
            istep_k = istep + (k-1)
            if (istep_k <= self%iend) then
                call self%production_function(istep + (k - 1), ibas)
                call self%transfer_function(istep + (k - 1), ibas)
                call self%local_riverflow_sum(istep + (k - 1), ibas) ! mm
            endif
        enddo
        call self%convert_to_model_obs2(iq, istep, ibas)
    end subroutine
end module