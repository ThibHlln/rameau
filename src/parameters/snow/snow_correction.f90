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
module mod_snow_correction
    use mod_parameter
    type :: snow_correction
        type(parameter) :: temperature = parameter( &
            value=0, lower=-20, upper=20, opti=.false., sameas=0 &
        )
        type(parameter) :: evaporation = parameter( &
            value=0, lower=-20, upper=20, opti=.false., sameas=0 &
        )
        type(parameter) :: rainfall_melting = parameter( &
            value=0, lower=0.001, upper=20, opti=.false., sameas=0 &
        )
        real :: rvalue
        real :: evalue
    contains
        procedure :: init => init_snow_correction
    end type

contains

    subroutine init_snow_correction(self)
        class(snow_correction), intent(inout) :: self

        self%rvalue = self%rainfall_melting%value * 0.01 + 1
        self%evalue = self%evaporation%value * 0.01 + 1
    end subroutine
end module mod_snow_correction