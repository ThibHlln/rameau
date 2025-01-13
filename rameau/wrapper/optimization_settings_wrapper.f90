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
module wrapper_optimization_settings
    use stdlib_kinds, only: i8 => int64
    use iso_c_binding
    use datetime_module
    use mod_optimization_settings, only : optimization_settings
    use mod_utils_strings

    implicit none
  
contains
  
    subroutine optimization_settings_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(optimization_settings), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine optimization_settings_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(optimization_settings), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine

    subroutine optimization_settings_set_starting_date(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(optimization_settings), pointer :: var
        type(datetime), pointer :: var1
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        call var%starting_date%init(var1)
    end subroutine

    subroutine optimization_settings_get_starting_date(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(optimization_settings), pointer :: var
        call c_f_pointer(ptr, var)
        ptr1 = c_loc(var%starting_date%date)
    end subroutine

    subroutine optimization_settings_set_ending_date(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(optimization_settings), pointer :: var
        type(datetime), pointer :: var1
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        call var%ending_date%init(var1)
    end subroutine

    subroutine optimization_settings_get_ending_date(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(optimization_settings), pointer :: var
        call c_f_pointer(ptr, var)
        ptr1 = c_loc(var%ending_date%date)
    end subroutine

    subroutine optimization_settings_set_transformation(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        character(len=c_char), intent(in) :: val(d + 1)

        type(optimization_settings), pointer :: var
        call c_f_pointer(ptr, var)
        if (allocated(var%transformation)) deallocate(var%transformation)
        allocate(character(d)::var%transformation)
        call copy_string_ctof(val, var%transformation)
    end subroutine

    subroutine optimization_settings_get_transformation_size(ptr, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d

        type(optimization_settings), pointer :: var
        call c_f_pointer(ptr, var)
        d = len(var%transformation)
    end subroutine

    subroutine optimization_settings_get_transformation(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        character(len=c_char), intent(out) :: val(d + 1)

        type(optimization_settings), pointer :: var
        call c_f_pointer(ptr, var)
        call copy_string_ftoc(var%transformation, val)
    end subroutine

    subroutine optimization_settings_set_method(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        character(len=c_char), intent(in) :: val(d + 1)

        type(optimization_settings), pointer :: var
        call c_f_pointer(ptr, var)
        if (allocated(var%method)) deallocate(var%method)
        allocate(character(d)::var%method)
        call copy_string_ctof(val, var%method)
    end subroutine

    subroutine optimization_settings_get_method_size(ptr, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d

        type(optimization_settings), pointer :: var
        call c_f_pointer(ptr, var)
        d = len(var%method)
    end subroutine

    subroutine optimization_settings_get_method(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        character(len=c_char), intent(out) :: val(d + 1)

        type(optimization_settings), pointer :: var
        call c_f_pointer(ptr, var)
        call copy_string_ftoc(var%method, val)
    end subroutine

    subroutine optimization_settings_set_maxit(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: val

        type(optimization_settings), pointer :: var
        call c_f_pointer(ptr, var)
        var%maxit = val
    end subroutine

    subroutine optimization_settings_get_maxit(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: val

        type(optimization_settings), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%maxit
    end subroutine

    subroutine optimization_settings_set_objective_function(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        character(len=c_char), intent(in) :: val(d + 1)

        type(optimization_settings), pointer :: var
        call c_f_pointer(ptr, var)
        if (allocated(var%objective_function)) deallocate(var%objective_function)
        allocate(character(d)::var%objective_function)
        call copy_string_ctof(val, var%objective_function)
    end subroutine

    subroutine optimization_settings_get_objective_function_size(ptr, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d

        type(optimization_settings), pointer :: var
        call c_f_pointer(ptr, var)
        d = len(var%objective_function)
    end subroutine

    subroutine optimization_settings_get_objective_function(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        character(len=c_char), intent(out) :: val(d + 1)

        type(optimization_settings), pointer :: var
        call c_f_pointer(ptr, var)
        call copy_string_ftoc(var%objective_function, val)
    end subroutine

    subroutine optimization_settings_get_selected_watersheds_size(ptr, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d

        type(optimization_settings), pointer :: var

        call c_f_pointer(ptr, var)
        if (allocated(var%selected_watersheds)) then
            d = size(var%selected_watersheds)
        else
            d = 0
        endif
    end subroutine

    subroutine optimization_settings_get_selected_watersheds(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        integer(c_int), intent(out) :: val(d)

        type(optimization_settings), pointer :: var

        call c_f_pointer(ptr, var)
        if (allocated(var%selected_watersheds)) then
            val(:) = var%selected_watersheds
        endif
    end subroutine

    subroutine optimization_settings_set_selected_watersheds(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        integer(c_int), intent(in) :: val(d)

        type(optimization_settings), pointer :: var

        call c_f_pointer(ptr, var)
        if (allocated(var%selected_watersheds)) deallocate(var%selected_watersheds)
        allocate(var%selected_watersheds(d))
        var%selected_watersheds(:) = val(:)
    end subroutine

    subroutine optimization_settings_set_verbose(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        logical(c_bool), intent(in) :: val

        type(optimization_settings), pointer :: var
        call c_f_pointer(ptr, var)
        var%verbose = val
    end subroutine

    subroutine optimization_settings_get_verbose(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        logical(c_bool), intent(out) :: val

        type(optimization_settings), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%verbose
    end subroutine
end module