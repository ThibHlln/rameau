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
module mod_gw_halflife
    use mod_parameter
    use mod_halflife

    type, extends(halflife) :: gw_halflife
        type(parameter) :: tdrain = parameter( &
            value=0, opti=.false., sameas=0, lower=0.05, upper=50 &
        )
        type(parameter) :: tbaseflow = parameter( &
            value=0, opti=.false., sameas=0, lower=0.05, upper=15 &
        )
    contains
        procedure :: init => init_gw_halflife
        procedure :: init_gw_halflife
    end type gw_halflife

contains

    subroutine init_gw_halflife(self, deltat, is_timestep)
        class(gw_halflife), intent(inout) :: self
        integer, intent(in) :: deltat
        logical, intent(in) :: is_timestep

        if ((self%tdrain%value > 0) .and. (self%tbaseflow%value) > 0.) then
            self%time%value = self%tdrain%value * self%tbaseflow%value / (self%tdrain%value + self%tbaseflow%value)
        else if (self%tdrain%value > 0.) then
            self%time%value = self%tdrain%value
        else
            self%time%value = self%tbaseflow%value
        endif

        call self%init_halflife(deltat, is_timestep)
    end subroutine init_gw_halflife
end module mod_gw_halflife