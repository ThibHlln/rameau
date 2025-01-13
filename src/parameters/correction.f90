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
module mod_correction
    use mod_parameter

    implicit none

    type :: correction
        type(parameter) :: rainfall = parameter( &
            value=0, opti=.false., lower=-10, upper=10, sameas=0 &
        )
        type(parameter) :: pet = parameter( &
            value=0, opti=.false., lower=-15, upper=15, sameas=0 &
        )
        type(parameter) :: area = parameter( &
            value=1, opti=.false., lower=0.001, upper=7., sameas=0 &
        )
    end type

end module mod_correction
