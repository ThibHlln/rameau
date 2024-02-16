module mod_extended_kalman_filter
    use mod_states
    use mod_matinv
    use random
    use mod_ridge_regression, only: cholesky_decomposition

    implicit none

    type :: extended_kalman_filter
        real, allocatable :: cross_correlation(:, :)
        real, allocatable :: correlation_obs(:, :)
        real, allocatable :: e_observation(:, :)
        real, allocatable :: k(:, :)
    contains
        procedure :: allocate_model
        procedure :: analysis
        procedure :: error_forecast
        procedure :: compute_k
    end type

contains

    subroutine allocate_model(self, nstate, nobs)
        class(extended_kalman_filter), intent(inout) :: self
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
        real, allocatable :: l(:, :)
        integer :: ier

        allocate(zeros(nstate))
        allocate(d(nstate*(nstate + 1)/2))
        allocate(f(nstate*(nstate + 1)/2))
        allocate(l(nstate, nstate))
        allocate(x(nstate))

        call cholesky_decomposition(cov(:, :), l)

        zeros = 0
        do i = 1, nstate
            do j = i, nstate
                d(j*(j-1)/2 + i) = cov(i, j)
            enddo
        enddo
        do i = 1, nstate
            do j = 1, i
                f((j-1)*(2*nstate-j)/2 + i) = l(i, j)
            enddo
        enddo
        call random_mvnorm(&
            nstate, &
            zeros, &
            d, &
            f, &
            .false., &
            x, &
            ier &
        )
    end subroutine

    subroutine error_forecast(self, estates, eobs)
        class(extended_kalman_filter), intent(inout) :: self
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

    subroutine compute_k(self)
        class(extended_kalman_filter), intent(inout) :: self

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
        class(extended_kalman_filter), intent(inout) :: self
        real, intent(in) :: obs(:)
        real, intent(in) :: obs_model(:)
        real, intent(inout) :: x(:)

        ! Analysis estimate
        x = x + matmul(self%k, obs - obs_model)
    end subroutine
end module