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
module mod_files
    type :: array_string
        character(len=:), allocatable :: txt
    end type

    type :: files
        character(len=:), allocatable :: rainfall
        character(len=:), allocatable :: pet
        character(len=:), allocatable :: snow
        character(len=:), allocatable :: temperature
        character(len=:), allocatable :: tree
        character(len=:), allocatable :: riverobs
        character(len=:), allocatable :: riverpumping
        character(len=:), allocatable :: groundwaterobs
        character(len=:), allocatable :: groundwaterpumping
        character(len=:), allocatable :: states
        type(array_string), allocatable :: groundwaterinfluence(:)
    end type
end module mod_files
