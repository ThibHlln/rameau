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
module mod_groundwater
    use mod_groundwater_reservoir
    use mod_storage
    use mod_parameter

    type :: groundwater
        integer :: observed_reservoir = 1
        logical :: direct_pumping = .false.
        real :: weight = 0.
        real, allocatable :: obslim(:)
        type(parameter) :: base_level = parameter( &
            value=0, opti=.false., sameas=0, lower=0, upper=0, bounds=.false. &
        )
        type(storage) :: storage
        type(groundwater_reservoir), allocatable :: res(:)
    end type
end module mod_groundwater