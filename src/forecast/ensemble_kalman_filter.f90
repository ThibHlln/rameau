module mod_ensemble_kalman_filter
    use mod_states
    use mod_matinv
    use random

    implicit none

    type :: ensemble_kalman_filter
        real, allocatable :: cross_correlation(:, :)
        real, allocatable :: correlation_obs(:, :)
        real, allocatable :: e_observation(:, :)
        real, allocatable :: k(:, :)
        real, allocatable :: k_tilde(:, :)
    contains
        procedure :: allocate_model
        procedure :: analysis
        procedure :: analysis_transform
        procedure :: error_forecast
        procedure :: compute_k
        procedure :: compute_k_tilde
    end type

contains

    subroutine allocate_model(self, nstate, nobs)
        class(ensemble_kalman_filter), intent(inout) :: self
        integer, intent(in) :: nstate, nobs

        if (allocated(self%cross_correlation)) deallocate(self%cross_correlation)
        allocate(self%cross_correlation(nstate, nobs))
        self%cross_correlation = 0.0

        if (allocated(self%correlation_obs)) deallocate(self%correlation_obs)
        allocate(self%correlation_obs(nobs, nobs))
        self%correlation_obs = 0.0

        if (allocated(self%k)) deallocate(self%k)
        allocate(self%k(nstate, nobs))
        self%k = 0.0

        if (allocated(self%k_tilde)) deallocate(self%k_tilde)
        allocate(self%k_tilde(nstate, nobs))
        self%k_tilde = 0.0

        if (allocated(self%e_observation)) deallocate(self%e_observation)
        allocate(self%e_observation(nobs, nobs))
        self%e_observation = 0.0
    end subroutine

    subroutine perturb_states(nstate, cov, x)
        integer, intent(in) :: nstate
        real, intent(in) :: cov(:, :)
        real, allocatable, intent(out) :: x(:)

        integer i, j
        real, allocatable :: zeros(:)
        real, allocatable :: d(:)
        real, allocatable :: f(:)
        integer :: ier

        allocate(zeros(nstate))
        allocate(d(nstate*(nstate + 1)/2))
        allocate(f(nstate*(nstate + 1)/2))
        allocate(x(nstate))

        zeros = 0.0
        do i = 1, nstate
            do j = i, nstate
                d(j*(j-1)/2 + i) = cov(i, j)
            enddo
        enddo
        call random_mvnorm(nstate, zeros, d, f, .true., x, ier)
    end subroutine

    subroutine error_forecast(self, estates, eobs)
        class(ensemble_kalman_filter), intent(inout) :: self
        real, intent(in) :: estates(:, :)
        real, intent(in) :: eobs(:, :)

        integer :: nstate
        integer :: nobs
        integer :: nens
        real, allocatable :: smean(:)
        real, allocatable :: omean(:)
        integer :: i
        real, allocatable :: estates2(:, :)
        real, allocatable :: tmp(:, :, :)
        real, allocatable :: eobs2(:, :)
        real, allocatable :: tmp2(:, :, :)

        nens = size(estates, dim=1)
        nstate = size(estates, dim=2)
        nobs = size(eobs, dim=2)
        allocate(smean(nstate))
        allocate(omean(nobs))
        allocate(estates2(nens, nstate))
        allocate(eobs2(nens, nobs))
        allocate(tmp(nens, nstate, nobs))
        allocate(tmp2(nens, nobs, nobs))

        smean = sum(estates, dim=1) / nens
        omean = sum(eobs, dim=1) / nens

        do i = 1, nens
            estates2(i, :) = estates(i, :) - smean
            eobs2(i, :) = eobs(i, :) - omean
            tmp(i, :, :) = matmul(transpose(estates2(i:i, :)), eobs2(i:i, :))
            tmp2(i, :, :) = matmul(transpose(eobs2(i:i, :)), eobs2(i:i, :))
        enddo

        self%cross_correlation = sum(tmp, dim=1) / (nens - 1)
        self%correlation_obs = sum(tmp2, dim=1) / (nens - 1)
    end subroutine

    subroutine compute_k_tilde(self)
        class(ensemble_kalman_filter), intent(inout) :: self
        real, allocatable :: tmp(:, :)
        real, allocatable :: tmp2(:, :)

        allocate(tmp, source=self%correlation_obs)
        allocate(tmp2, source=self%correlation_obs)

        tmp = sqrt(max(self%correlation_obs + self%e_observation, 0.0))
        tmp2 = tmp + sqrt(max(self%e_observation, 0.0))

        ! Inverse of matrice
        if (size(tmp, dim=1) == 1) then
            tmp = matinv1(tmp)
            tmp2 = matinv1(tmp2)
        elseif (size(tmp, dim=1) == 2) then
            tmp = matinv2(tmp)
            tmp2 = matinv2(tmp2)
        endif

        tmp = transpose(tmp)
        tmp = matmul(tmp, tmp2)
        self%k_tilde = matmul(self%cross_correlation, tmp)
    end subroutine

    subroutine compute_k(self)
        class(ensemble_kalman_filter), intent(inout) :: self

        real, allocatable :: tmp(:, :)

        allocate(tmp, source=self%correlation_obs)

        ! Kalman gain
        tmp = self%correlation_obs + self%e_observation

        ! Inverse of matrice
        if (size(tmp, dim=1) == 1) then
            tmp = matinv1(tmp)
        elseif (size(tmp, dim=1) == 2) then
            tmp = matinv2(tmp)
        endif

        self%k = matmul(self%cross_correlation, tmp)
    end subroutine

    subroutine analysis(self, obs, obs_model, x)
        class(ensemble_kalman_filter), intent(inout) :: self
        real, intent(in) :: obs(:)
        real, intent(in) :: obs_model(:)
        real, intent(inout) :: x(:)

        ! Analysis estimate
        x = x + matmul(self%k, obs - obs_model)
    end subroutine

    subroutine analysis_transform(self, obs_model, x)
        class(ensemble_kalman_filter), intent(inout) :: self
        real, intent(in) :: obs_model(:)
        real, intent(inout) :: x(:)

        ! Obsprime = 0.0
        x = x + matmul(self%k_tilde, 0.0 - obs_model)
    end subroutine
end module