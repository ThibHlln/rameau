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
program main
    use mod_main

    implicit none

    integer :: ilength
    integer :: ierr = 0

    character(len=1024) :: file_toml
    type(toml_error), allocatable, target :: error

    call get_command_argument(1, file_toml, ilength, ierr)
    if (ierr == 0) then
        select case (file_toml)
            case ('-h', '--help')
                call print_help()
                stop
        end select
    else
        call print_help()
        stop
    end if

    call run_main(file_toml, error)
    if (allocated(error)) stop error%message
end program
