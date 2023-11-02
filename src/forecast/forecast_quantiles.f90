module mod_forecast_quantiles

    implicit none

    type :: forecast_quantiles
        integer, allocatable :: num(:, :)
        real, allocatable :: remainder(:)
    contains
        procedure :: init => init_forecast_quantiles
    end type

contains

    subroutine init_forecast_quantiles(self, quantiles, nmembers)
        class(forecast_quantiles), intent(inout) :: self
        integer, intent(in) :: quantiles(:)
        integer, intent(in) :: nmembers

        integer :: i
        real :: real_num
        integer :: nquantiles

        nquantiles = size(quantiles)
        if (allocated(self%num)) deallocate(self%num)
        allocate(self%num(nquantiles, 2))
        if (allocated(self%remainder)) deallocate(self%remainder)
        allocate(self%remainder(nquantiles))

        do i = 1, nquantiles
            real_num = 1 + quantiles(i) * (nmembers - 1) * 0.01
            self%num(i, 1) = max(floor(real_num), 1)
            self%num(i, 2) = min(1 + floor(real_num), nmembers)
            self%remainder(i) = real_num - self%num(i, 1)
        enddo
    end subroutine
end module