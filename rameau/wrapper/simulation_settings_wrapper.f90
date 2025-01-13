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
module simulation_settings_wrapper
    use stdlib_kinds, only: i8 => int64
    use iso_c_binding
    use datetime_module
    use mod_simulation_settings
    use mod_utils_strings

    implicit none

contains
    subroutine simulation_settings_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(simulation_settings), pointer :: var

        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine simulation_settings_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(simulation_settings), pointer :: var

        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine

    subroutine simulation_settings_set_name(ptr, name, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        character(c_char), intent(in) :: name(d+1)

        type(simulation_settings), pointer :: var
        call c_f_pointer(ptr, var)
        if (allocated(var%name)) deallocate(var%name)
        allocate(character(d)::var%name)
        call copy_string_ctof(name, var%name)
    end subroutine

    subroutine simulation_settings_get_name_size(ptr, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d

        type(simulation_settings), pointer :: var
        call c_f_pointer(ptr, var)
        d = len(var%name)
    end subroutine

    subroutine simulation_settings_get_name(ptr, name, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        character(c_char), intent(out) :: name(d+1)

        type(simulation_settings), pointer :: var
        call c_f_pointer(ptr, var)
        call copy_string_ftoc(var%name, name)
    end subroutine

    subroutine simulation_settings_set_starting_date(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(simulation_settings), pointer :: var
        type(datetime), pointer :: var1
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        call var%starting_date%init(var1)
    end subroutine

    subroutine simulation_settings_get_starting_date(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(simulation_settings), pointer :: var
        call c_f_pointer(ptr, var)
        ptr1 = c_loc(var%starting_date%date)
    end subroutine

    subroutine simulation_settings_set_spinup_settings(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(simulation_settings), pointer :: var
        type(spinup_settings), pointer :: var1

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        var%spinup_opts = var1
    end subroutine

    subroutine simulation_settings_get_spinup_settings(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(simulation_settings), pointer :: var

        call c_f_pointer(ptr, var)
        ptr1 = c_loc(var%spinup_opts)
    end subroutine
end module