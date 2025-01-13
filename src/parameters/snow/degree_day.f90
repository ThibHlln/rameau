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
module mod_degree_day
    use mod_parameter

    type :: degree_day
        type(parameter) :: coefficient = parameter( &
            value=0, lower=0.001, upper=7, opti=.false., sameas=0 &
        )
        type(parameter) :: temperature = parameter( &
            value=0, lower=-2, upper=2, opti=.false., sameas=0 &
        )
        real :: cvalue
    contains
        procedure :: init => init_degree_day
    end type degree_day

contains

    subroutine init_degree_day(self, deltat)
        class(degree_day), intent(inout) :: self
        integer, intent(in) :: deltat

        self%cvalue = self%coefficient%value * deltat / 86400.
    end subroutine init_degree_day
end module mod_degree_day