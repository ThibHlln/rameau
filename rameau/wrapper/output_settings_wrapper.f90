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
module output_settings_wrapper
    use iso_c_binding
    use mod_output_settings

    implicit none

contains

    subroutine output_settings_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(output_settings), pointer :: var

        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine output_settings_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(output_settings), pointer :: var

        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine

    subroutine output_settings_set_bool(ptr, val, id) bind(c)
        type(c_ptr), intent(in) :: ptr
        logical(c_bool), intent(in) :: val
        integer(c_int), intent(in) :: id

        type(output_settings), pointer :: var

        call c_f_pointer(ptr, var)

        if (id == 0) then
            var%budget = val
        else if (id == 1) then
            var%metrics = val
        else if (id == 2) then
            var%parameters = val
        else if (id == 3) then
            var%states = val
        else if (id == 4) then
            var%toml = val
        endif
    end subroutine

    subroutine output_settings_get_bool(ptr, val, id) bind(c)
        type(c_ptr), intent(in) :: ptr
        logical(c_bool), intent(out) :: val
        integer(c_int), intent(in) :: id

        type(output_settings), pointer :: var

        call c_f_pointer(ptr, var)

        if (id == 0) then
            val = var%budget
        else if (id == 1) then
            val = var%metrics
        else if (id == 2) then
            val = var%parameters
        else if (id == 3) then
            val = var%states
        else if (id == 4) then
            val = var%toml
        endif
    end subroutine
end module