module mod_extended_kalman_filter
    use mod_states
    use mod_matinv

    implicit none

    type :: extended_kalman_filter
        real, allocatable :: h_forecast(:)
        real, allocatable :: h_analysis(:)
        real, allocatable :: e_analysis(:, :)
        real, allocatable :: e_forecast(:, :)
        real, allocatable :: m_lin(:, :)
        real, allocatable :: h_lin(:, :)
        real, allocatable :: h_lin_t(:, :)
        real, allocatable :: e_model(:, :)
        real, allocatable :: e_observation(:, :)
        real, allocatable :: k(:, :)
    contains
        procedure :: allocate_model
        procedure :: allocate_obs
        procedure :: analysis
        procedure :: error_forecast
    end type

contains

    subroutine allocate_model(self, ndim)
        class(extended_kalman_filter), intent(inout) :: self
        integer, intent(in) :: ndim

        allocate(self%h_analysis(ndim))
        self%h_analysis = 0.0

        allocate(self%h_forecast(ndim))
        self%h_forecast = 0.0

        allocate(self%e_analysis(ndim, ndim))
        self%e_analysis = 0.0

        allocate(self%e_forecast(ndim, ndim))
        self%e_forecast = 0.0

        allocate(self%e_model(ndim, ndim))
        self%e_model = 0.0

        allocate(self%m_lin(ndim, ndim))
        self%m_lin = 0.0
    end subroutine

    subroutine allocate_obs(self, ndim)
        class(extended_kalman_filter), intent(inout) :: self
        integer, intent(in) :: ndim

        integer :: n

        n = size(self%e_forecast, dim=1)

        if (allocated(self%h_lin)) deallocate(self%h_lin)
        allocate(self%h_lin(ndim, n))
        self%h_lin = 0.0

        if (allocated(self%h_lin_t)) deallocate(self%h_lin_t)
        allocate(self%h_lin_t(n, ndim))
        self%h_lin_t = 0.0

        if (allocated(self%e_observation)) deallocate(self%e_observation)
        allocate(self%e_observation(ndim, ndim))
        self%e_observation = 0.0

        if (allocated(self%k)) deallocate(self%k)
        allocate(self%k(n, ndim))
        self%k = 0.0
    end subroutine

    subroutine error_forecast(self)
        class(extended_kalman_filter), intent(inout) :: self

        self%e_forecast = matmul(self%m_lin, self%e_analysis)
        self%e_forecast = matmul(self%e_forecast, transpose(self%m_lin)) + self%e_model
    end subroutine

    subroutine analysis(self, obs, obs_model)
        class(extended_kalman_filter), intent(inout) :: self
        real, intent(in) :: obs(:)
        real, intent(in) :: obs_model(:)

        real, allocatable :: tmp(:, :)
        real, allocatable :: tmp2(:, :)
        real, allocatable :: eye(: ,:)

        integer :: i

        allocate(tmp, source=self%h_lin)
        allocate(tmp2, source=self%e_observation)
        allocate(eye, source=self%e_analysis)
        eye = 0.0
        do i = 1, size(self%e_analysis, dim=1)
            eye(i, i) = 1.0
        enddo

        self%h_lin_t = transpose(self%h_lin)

        ! Kalman gain
        tmp = matmul(self%h_lin, self%e_forecast)
        tmp2 = matmul(tmp, self%h_lin_t) + self%e_observation

        ! Inverse of matrice
        if (size(tmp2, dim=1) == 1) then
            tmp2 = matinv1(tmp2)
        elseif (size(tmp2, dim=1) == 2) then
            tmp2 = matinv2(tmp2)
        endif
        self%k = matmul(self%e_forecast, self%h_lin_t)
        self%k = matmul(self%k, tmp2)

        ! Analysis estimate
        self%h_analysis = self%h_forecast + matmul(self%k, obs - obs_model)
            
        ! Analysis error covariance matrix
        self%e_analysis = (eye + matmul(self%k, self%h_lin))
        self%e_analysis = matmul(self%e_analysis, self%e_forecast)
    end subroutine
end module