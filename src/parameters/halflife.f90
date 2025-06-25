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
module mod_halflife
    use mod_parameter

    real, parameter :: xlog2 = log(2.)

    type, public :: halflife
        type(parameter) :: time
        real :: value = 0.0
    contains
        procedure :: init => init_halflife
        procedure :: init_halflife
    end type

contains

    subroutine init_halflife(self, deltat, is_timestep)
        class(halflife), intent(inout) :: self
        integer, intent(in) :: deltat
        logical, intent(in) :: is_timestep

        real :: val

        if (.not. is_timestep) then
            val = self%time%value * 30.4375 * 86400.  ! Months to seconds
        else
            val = self%time%value ! Given in time steps
        endif

        if (val > 0.) then
            if (.not. is_timestep) then
                self%value = 1. / (1. - exp(-xlog2 * deltat / val))
            else
                self%value = 1. / (1. - exp(-xlog2 / val))
            endif
        else
            self%value = 1.
        endif

    end subroutine init_halflife
end module mod_halflife