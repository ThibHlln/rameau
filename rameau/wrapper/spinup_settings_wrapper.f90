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
module spinup_settings_wrapper
    use stdlib_kinds, only: i8 => int64
    use iso_c_binding
    use datetime_module
    use mod_spinup_settings

    implicit none

contains
    subroutine spinup_settings_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(spinup_settings), pointer :: var

        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine spinup_settings_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(spinup_settings), pointer :: var

        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine

    subroutine spinup_settings_set_cycles(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: val

        type(spinup_settings), pointer :: var
        call c_f_pointer(ptr, var)
        var%cycles = val
    end subroutine

    subroutine spinup_settings_get_cycles(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: val

        type(spinup_settings), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%cycles
    end subroutine

    subroutine spinup_settings_set_starting_date(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(spinup_settings), pointer :: var
        type(datetime), pointer :: var1
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        call var%starting_date%init(var1)
    end subroutine

    subroutine spinup_settings_get_starting_date(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(spinup_settings), pointer :: var
        call c_f_pointer(ptr, var)
        ptr1 = c_loc(var%starting_date%date)
    end subroutine

    subroutine spinup_settings_set_ending_date(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(spinup_settings), pointer :: var
        type(datetime), pointer :: var1

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        call var%ending_date%init(var1)
    end subroutine

    subroutine spinup_settings_get_ending_date(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(spinup_settings), pointer :: var

        call c_f_pointer(ptr, var)
        ptr1 = c_loc(var%ending_date%date)
    end subroutine
end module