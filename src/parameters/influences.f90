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
module mod_influence
    use mod_pumping_reservoir

    type :: influence
        type(pumping_reservoir), allocatable :: gwi(:)
    contains
        procedure :: init => init_influences
    end type

contains

    subroutine init_influences(self, n)
        class(influence), intent(inout) :: self
        integer, intent(in) :: n

        type(pumping_reservoir), allocatable :: tmp(:)
        integer :: m

        m = 0

        if (allocated(self%gwi)) then
            if (size(self%gwi) /= n) then
                allocate(tmp(size(self%gwi)))
                tmp = self%gwi
                deallocate(self%gwi)
                allocate(self%gwi(n))
                m = min(n, size(tmp))
                self%gwi(1:m) = tmp(1:m)
            endif
        else
            allocate(self%gwi(n))
        endif
    end subroutine
end module