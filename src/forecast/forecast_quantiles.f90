! Copyright 2025, BRGM
! 
! This file is part of Rameau.
! 
! Rameau is free software: you can redistribute it and/or modify it under the
! terms of the GNU General Public License as published by the Free Software
! Foundation, either version 3 of the License, or (at your option) any later
! version.
! 
! Rameau is distributed in the hope that it will be useful, but WITHOUT ANY
! WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A
! PARTICULAR PURPOSE. See the GNU General Public License for more details.
! 
! You should have received a copy of the GNU General Public License along with
! Rameau. If not, see <https://www.gnu.org/licenses/>.
!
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