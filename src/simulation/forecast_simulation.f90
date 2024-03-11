module mod_forecast_simulation
    use mod_simulation
    use mod_opti_simulation
    use mod_forecast_output_collection
    use mod_forecast_settings
    use mod_states
    use mod_ensemble_kalman_filter
    use mod_abstract_input_output
    use random
    use stdlib_kinds, only: i8 => int64
    use stdlib_sorting
    use stdlib_random, only: random_seed
    use stdlib_stats_distribution_normal, only: rvs_normal
    use stdlib_stats_distribution_uniform, only: rvs_uniform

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
        procedure, private :: get_local_state_dim
        procedure, private :: open_local_state
        procedure, private :: check_limit_states
        procedure, private :: compute_covariance
        procedure, private :: convert_to_model_obs2
        procedure, private :: foreward_model
        procedure, private :: perturb_meteo
        procedure, private :: apply_meteo
        procedure, private :: get_q10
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

        estates = max(estates, 1e-3)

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
        real, intent(out) :: cov(:, :)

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

        cov = 0.01 * cov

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
                watersheds(ibas)%river%concentration%delayed_flow( &
                    self%flow_local(:, ibas), iq)
            call self%riverflow_sum(iq, ibas) ! Intantaneous m3/s
            oc%riverflow%data(iq, ibas) = oc%riverflow%data(iq, ibas) + &
                sum(self%delayed_data(iq, ibas))
        endif
        call self%watertable_simulation(ih, ibas)

        end associate
    end subroutine

    subroutine perturb_meteo(self, ibas, nens, petp)
        class(forecast_simulation), intent(inout) :: self
        integer, intent(in) :: ibas
        integer, intent(in) :: nens
        real, allocatable, intent(out) :: petp(:, :, :)

        real :: w
        real :: epsilonp
        real :: tau(2)
        real, allocatable :: rho(:, :)
        real, allocatable :: s(:, :)
        real, allocatable :: up(:, :)
        real, allocatable :: phip(:, :)

        integer :: i, j, k
        integer :: seed_put, seed_get


        allocate(rho(self%inputc%rainfall%ntimestep, 2))
        allocate(s(2, nens))
        allocate(up(2, nens))
        allocate(phip(2, nens))
        allocate(petp(self%inputc%rainfall%ntimestep, 2, nens))

        w = 0.
        epsilonp = 0.65
        tau = (/86400., 2 * 86400./)
        rho(:, 1) = 1 - self%deltat / tau(1)
        rho(:, 2) = 1 - self%deltat / tau(2)
        s = 0.0
        up = 0.0
        phip = 0.0

        seed_put = 1
        call random_seed(seed_put, seed_get)

        ! Error initialization
        do i = 1, 2
            do j = 1, nens
                s(i, j) = rvs_uniform()
            enddo
        enddo

        do i = 1, self%inputc%rainfall%ntimestep
            seed_put = 1 + i
            call random_seed(seed_put, seed_get)

            do j = 1, 2
                do k = 1, nens
                    ! White noise
                    w = rvs_normal()
                    ! Error time evolution
                    s(j, k) = rho(i, j) * s(j, k) + sqrt(1 - rho(i, j)**2) * w
                enddo
            enddo

            ! Generation of uniform random numbers
            up = 0.5 * erfc(s / sqrt(2.0))

            ! Generation of the multiplicative perturbations of model inputs
            phip = (1 - epsilonp) + 2 * up * epsilonp

            petp(i, 1, :) = self%inputc%rainfall%data(i, ibas) * phip(1, :)
            petp(i, 2, :) = self%inputc%pet%data(i, ibas) * phip(2, :)
        enddo
        
        petp = max(petp, 0.0)
    end subroutine

    subroutine get_q10(self, ibas, q10)
        class(forecast_simulation), intent(inout) :: self
        integer, intent(in) :: ibas
        real, intent(out) :: q10

        real :: real_num
        integer :: nmembers

        real, allocatable :: values(:)
        integer :: num(2)
        real :: remainder

        q10 = 0.0

        nmembers = count( &
            self%inputc%riverobs%data(:, ibas) /= self%inputc%riverobs%nodata, &
            dim=1 &
        )

        if (nmembers > 0) then
            allocate(values(nmembers))
            values = pack( &
                self%inputc%riverobs%data(:, ibas), &
                self%inputc%riverobs%data(:, ibas) /= self%inputc%riverobs%nodata &
            )

            real_num = 1 + 10. * (nmembers - 1) * 0.01
            num(1) = max(floor(real_num), 1)
            num(2) = min(1 + floor(real_num), nmembers)
            remainder = real_num - num(1)

            call ord_sort(values)

            q10 = (1 - remainder) * values(num(1)) + remainder * values(num(2))
        endif
    end subroutine

    subroutine apply_meteo(self, ibas, petp)
        class(forecast_simulation), intent(inout) :: self
        integer, intent(in) :: ibas
        real, intent(in) :: petp(:, :)

        self%inputc%rainfall%data(:, ibas) = petp(:, 1)
        self%inputc%pet%data(:, ibas) = petp(:, 2)
    end subroutine

    subroutine local_run_kalman(self, istart, iend, ibas)
        class(simulation), intent(inout) :: self
        integer, intent(in) :: istart
        integer, intent(in) :: iend
        integer, intent(in) :: ibas

        integer :: i, j, k, iq
        integer :: istep
        integer :: ndelay
        integer :: nobs_dim
        integer :: nens
        integer :: nobs_kalman
        type(ensemble_kalman_filter) :: ekf
        integer :: nstate, nstate2
        integer(kind=i8) :: istart_ekf
        logical, allocatable :: cond_ekf(:)
        logical :: cond

        real, allocatable :: estates(:, :)
        real, allocatable :: estates_var(:, :)
        real, allocatable :: eobs(:, :)
        real, allocatable :: dx(:)
        real, allocatable :: dpert(:, :)
        real, allocatable :: obs(:)
        real, allocatable :: obspert(:, :)
        real, allocatable :: estates_forward(:)

        real, allocatable :: petp_ens(:, :, :)
        real, allocatable :: petp_save(:, :)

        real :: q10
        real :: mea
        integer :: n

        associate( &
            watershed => self%watershed_tree%watersheds(ibas), &
            conc => self%watershed_tree%watersheds(ibas)%river%concentration, &
            oc => self%outputc &
        )

        allocate(cond_ekf(2))

        ! Initialize variable
        q10 = 0.0
        mea = 0.0
        self%flow_local(istart:iend, ibas) = 0.0
        self%iend = iend
        cond = .false.
        ! Number of time step for smoother
        ndelay = conc%iceiling - conc%ifloor + 1
        ! Ensemble size
        nens = 100

        n = 0
        if (self%watershed_tree%watersheds(ibas)%thornthwaite%capacity%value /= 0.) then
            n = n + 1
        endif
        if (self%watershed_tree%watersheds(ibas)%edijatno%capacity%value /= 0.) then
            n = n + 1
        endif
        if (self%watershed_tree%watersheds(ibas)%transfer%runoffseepage%value > 0) then
            n = n + 1
        endif

        select type(self)
        class is (forecast_simulation)
            ! Model inputs perturbation
            allocate(petp_save(self%inputc%rainfall%ntimestep, 2))
            petp_save(:, 1) = self%inputc%rainfall%data(:, ibas)
            petp_save(:, 2) = self%inputc%pet%data(:, ibas)
            call self%perturb_meteo(ibas, nens, petp_ens)
            
            ! Get Q10
            !if (allocated(self%inputc%riverobs%data)) then
            !    call self%get_q10(ibas, q10)
            !endif

            ! Get dimension of states vector
            call self%get_local_state_dim(ibas, nstate)

            ! Size of states to update
            nstate2 = nstate * ndelay

            ! Allocation
            allocate(estates(nstate2, nens))
            allocate(estates_forward(nstate2))
            allocate(estates_var(nstate, nstate))
            allocate(dx(nstate))
            estates = 0.0
            estates_var = 0.0
            estates_forward = 0.0
            dx = 0.0

            ! Maximum number of observations to take into account
            nobs_kalman = 0
            if (watershed%forecast%river%ikalman_start /= huge(ii)) then
                nobs_kalman = nobs_kalman + 1
            endif
            if (watershed%forecast%groundwater%ikalman_start /= huge(ii)) then
                nobs_kalman = nobs_kalman + 1
            endif

            ! Start of the enkf
            istart_ekf = min( &
                watershed%forecast%river%ikalman_start, &
                watershed%forecast%groundwater%ikalman_start &
            )

            ! Warm up for all ensemble members
            ! Initialize estates
            do i = 1, nens
                call self%open_local_state(ibas, estates(:nstate, i), 1)
                call self%apply_meteo(ibas, petp_ens(:, :, i))
                if (self%sim_opts%spinup_opts%cycles > 0) then
                    do j = 1, self%sim_opts%spinup_opts%cycles
                        do iq = self%sim_opts%spinup_opts%istarting_date + conc%iceiling, &
                            self%sim_opts%spinup_opts%iending_date + conc%iceiling
                            istep = iq - conc%iceiling
                            call self%foreward_model(ndelay, iq, istep, ibas, estates(:, i))
                        enddo
                    enddo
                endif
                !call self%compute_covariance(istart, &
                !    self%inputc%rainfall%ntimestep, ibas, nstate, estates_var(:, :, i))
            enddo

            ! Loop over obs time step
            do i = istart + conc%iceiling, iend + conc%iceiling
                ! istep : loop mm reservoirs
                ! 1 <= istep <= iend = ntimestep
                istep = i - conc%iceiling

                cond = .false.
                ! If data assimilation initializing variable
                if (i >= max(istart_ekf, 1 + conc%iceiling)) then
                    ! Get observation dimension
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

                    ! If observations available
                    if (cond) then
                        ! Allocations
                        if (allocated(obs)) deallocate(obs)
                        allocate(obs(nobs_dim))
                        obs = 0.0
                        if (allocated(obspert)) deallocate(obspert)
                        allocate(obspert(nobs_dim, nens))
                        obspert = 0.0
                        if (allocated(dpert)) deallocate(dpert)
                        allocate(dpert(nobs_dim, nens))
                        dpert = 0.0
                        call ekf%allocate_model(nstate2, nobs_dim)

                        if (allocated(eobs)) deallocate(eobs)
                        allocate(eobs(nobs_dim, nens))
                        eobs = 0.

                        ! Get observations
                        call self%open_obs(i, istep, ibas, obs, 1)

                        ! Error observations
                        if (nobs_dim == 1) then
                            if (cond_ekf(1)) then
                                ekf%e_observation = (0.1 * obs(1)) **2!max(q10**2, (0.1 * obs(1)) **2)
                            else
                                ekf%e_observation = 0.01
                            endif
                        else
                            ekf%e_observation(1, 1) = (0.1 * obs(1)) **2
                            ekf%e_observation(2, 2) = 0.01
                        endif
                    endif
                endif

                ! Loop over ensemble members
                do j = 1, nens
                    ! Perturbation of previous state
                    ! Perturb only if observation available
                    !if (cond) then
                    !    call perturb_states(nstate, estates_var(:, :, j), dx)
                    !    estates(:nstate, j) = estates(:nstate, j) + dx
                    !    ! Check limit states after perturbations
                    !    call self%check_limit_states(ibas, estates(:nstate, j))
                    !endif

                    call self%open_local_state(ibas, estates(:nstate, j), 2)
                    call self%apply_meteo(ibas, petp_ens(istep:istep + ndelay - 1, :, j))
                    call self%foreward_model(ndelay, i, istep, ibas, estates(:, j))
                    if (cond) then
                        ! Get observation model equivalent
                        call self%open_obs_model(i, istep, ibas, eobs(:, j), 1)
                    endif
                enddo

                ! Data Assimilation
                if (cond) then
                    ! Observation error covariance matrix
                    dpert = 0.0
                    do j = 1, nobs_dim
                        if (ekf%e_observation(j, j) /= 0.0) then
                            dpert(j, :) = rvs_normal(0.0, sqrt(ekf%e_observation(j, j)), nens) 
                        endif
                    enddo
                    do j = 1, nens
                        obspert(:, j) = obs + dpert(:, j)
                    enddo

                    ! Negative values not allowed
                    if (nobs_dim == 1) then
                        if (cond_ekf(1)) then
                            obspert = max(obspert, 0.0)
                        endif
                    else
                        obspert(1, :) = max(obspert(1, :), 0.0)
                    endif
                    ! Forecast error
                    call ekf%error_forecast(estates, eobs)

                    ! Compute K
                    call ekf%compute_k()

                    ! Analysis
                    do j = 1, nens
                        call ekf%analysis(obspert(:, j), eobs(:, j), estates(:, j))
                        ! Check limit states after analysis
                        call self%check_limit_states(ibas, estates(:, j))
                    enddo
                    
                    ! Variance of states
                    do j = 1, nstate
                        mea = sum(estates(j, :)) / nens
                        estates_var(j, j) = sum((estates(j, :) - mea)**2) / (nens - 1)
                    enddo
                    estates_var = sqrt(estates_var)
                    estates_var(1:n, 1:n) =  max(3., min(1.2, estates_var(1:n, 1:n)))

                    ! Perturb ensemble states
                    do j = 1, nens
                        do k = 1, nstate
                            dx(k) = rvs_normal(0.0, estates_var(k, k))
                        enddo
                        estates(:nstate, j) = estates(:nstate, j) + dx
                        call self%check_limit_states(ibas, estates(:nstate, j))
                    enddo
                endif

                ! Forward model converts states to model observations
                estates_forward(:nstate) = sum(estates(:nstate, :), dim=2) / nens
                call self%open_local_state(ibas, estates_forward(:nstate), 2) ! Set
                call self%apply_meteo(ibas, petp_save(istep:istep + ndelay - 1, :))
                call self%foreward_model(ndelay, i, istep, ibas, estates_forward)
            enddo
        
        end select

        end associate
    end subroutine

    subroutine foreward_model(self, ndelay, iq, istep, ibas, estates)
        class(forecast_simulation), intent(inout) :: self
        integer, intent(in) :: ndelay
        integer, intent(in) :: iq
        integer, intent(in) :: istep
        integer, intent(in) :: ibas
        real, intent(out) :: estates(:)

        integer :: k, k1, k2
        integer :: istep_k
        integer :: nstate

        nstate = size(estates) / ndelay

        do k = 1, ndelay
            istep_k = istep + (k-1)
            if (istep_k <= self%iend) then
                k1 = 1 + (k - 1) * nstate
                k2 = k * nstate
                call self%production_function(istep_k, ibas)
                call self%transfer_function(istep_k, ibas)
                call self%local_riverflow_sum(istep_k, ibas) ! mm
                call self%open_local_state(ibas, estates(k1:k2), 1)
            endif
        enddo
        call self%convert_to_model_obs2(iq, istep, ibas)
    end subroutine
end module