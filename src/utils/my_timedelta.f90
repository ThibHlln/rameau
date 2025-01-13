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

module mod_my_timedelta
    use datetime_module

    implicit none

    integer, private :: ii

    type :: my_timedelta
        type(timedelta) :: delta
        integer :: delta_sec = huge(ii)
    contains
        procedure :: init => init_from_timedelta
        procedure :: init_from_sec => init_from_sec_timedelta
    end type

contains

    subroutine init_from_timedelta(self, delta)
        class(my_timedelta), intent(inout) :: self
        type(timedelta), intent(in) :: delta

        self%delta = delta
        self%delta_sec = int(delta%total_seconds())
    end subroutine

    subroutine init_from_sec_timedelta(self, delta_sec)
        class(my_timedelta), intent(inout) :: self
        integer, intent(in) :: delta_sec

        self%delta_sec = delta_sec
        self%delta = timedelta(seconds=delta_sec)
    end subroutine
end module
