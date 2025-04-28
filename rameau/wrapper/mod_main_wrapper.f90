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
module wrapper_mod_main
    use iso_c_binding
    use mod_main
    use mod_utils_strings
    use tomlf_error, only : toml_error

    implicit none

contains

    subroutine main_run_main(file_toml) bind(c)
        character(kind=c_char), intent(in) :: file_toml(1024 + 1)

        character(len=1024) :: file_toml1
        type(toml_error), allocatable, target :: error

        call copy_string_ctof(file_toml, file_toml1)
        if (trim(file_toml1) /= "") then
            select case (trim(file_toml1))
                case ('-h', '--help')
                    call print_help()
                    return
            end select
        else
            call print_help()
            return
        end if
        call run_main(file_toml1, error)
        if (allocated(error)) print*, error%message
    end subroutine

end module