module wrapper_optimization
    use iso_c_binding
    use datetime_module
    use mod_optimization, only : optimization
    use mod_utils_strings

    implicit none
  
    public

contains
  
    subroutine optimization_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(optimization), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine optimization_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(optimization), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine

    subroutine optimization_set_default_starting_date(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        integer :: i
        type(optimization), pointer :: var
        call c_f_pointer(ptr, var)
        var%starting_date = datetime(huge(i), 1, 1, 0, 0, 0)
    end subroutine

    subroutine optimization_set_default_ending_date(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        integer :: i
        type(optimization), pointer :: var
        call c_f_pointer(ptr, var)
        var%ending_date = datetime(huge(i), 1, 1, 0, 0, 0)
    end subroutine
  
    subroutine optimization_set_starting_date(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(optimization), pointer :: var
        type(datetime), pointer :: var1
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        var%starting_date = var1
    end subroutine

    subroutine optimization_get_starting_date(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(optimization), pointer :: var
        call c_f_pointer(ptr, var)
        ptr1 = c_loc(var%starting_date)
    end subroutine

    subroutine optimization_set_ending_date(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(optimization), pointer :: var
        type(datetime), pointer :: var1
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        var%ending_date = var1
    end subroutine

    subroutine optimization_get_ending_date(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(optimization), pointer :: var
        call c_f_pointer(ptr, var)
        ptr1 = c_loc(var%ending_date)
    end subroutine

    subroutine optimization_set_cycles(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: val

        type(optimization), pointer :: var
        call c_f_pointer(ptr, var)
        var%cycles = val
    end subroutine

    subroutine optimization_get_cycles(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: val

        type(optimization), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%cycles
    end subroutine

    subroutine optimization_set_transformation(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        character(len=c_char), intent(in) :: val(d + 1)

        type(optimization), pointer :: var
        call c_f_pointer(ptr, var)
        if (allocated(var%transformation)) deallocate(var%transformation)
        allocate(character(d)::var%transformation)
        call copy_string_ctof(val, var%transformation)
    end subroutine

    subroutine optimization_get_transformation_size(ptr, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d

        type(optimization), pointer :: var
        call c_f_pointer(ptr, var)
        d = len(var%transformation)
    end subroutine

    subroutine optimization_get_transformation(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        character(len=c_char), intent(out) :: val(d + 1)

        type(optimization), pointer :: var
        call c_f_pointer(ptr, var)
        call copy_string_ftoc(var%transformation, val)
    end subroutine

    subroutine optimization_set_selected_basins(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        character(len=c_char), intent(in) :: val(d + 1)

        type(optimization), pointer :: var
        call c_f_pointer(ptr, var)
        if (allocated(var%selected_basins)) deallocate(var%selected_basins)
        allocate(character(d)::var%selected_basins)
        call copy_string_ctof(val, var%selected_basins)
    end subroutine

    subroutine optimization_get_selected_basins_size(ptr, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d

        type(optimization), pointer :: var
        call c_f_pointer(ptr, var)
        d = len(var%selected_basins)
    end subroutine

    subroutine optimization_get_selected_basins(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        character(len=c_char), intent(out) :: val(d + 1)

        type(optimization), pointer :: var
        call c_f_pointer(ptr, var)
        call copy_string_ftoc(var%selected_basins, val)
    end subroutine

    subroutine optimization_set_maxit(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: val

        type(optimization), pointer :: var
        call c_f_pointer(ptr, var)
        var%maxit = val
    end subroutine

    subroutine optimization_get_maxit(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: val

        type(optimization), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%maxit
    end subroutine

    subroutine optimization_set_objective_function(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        character(len=c_char), intent(in) :: val(d + 1)

        type(optimization), pointer :: var
        call c_f_pointer(ptr, var)
        if (allocated(var%objective_function)) deallocate(var%objective_function)
        allocate(character(d)::var%objective_function)
        call copy_string_ctof(val, var%objective_function)
    end subroutine

    subroutine optimization_get_objective_function_size(ptr, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d

        type(optimization), pointer :: var
        call c_f_pointer(ptr, var)
        d = len(var%objective_function)
    end subroutine

    subroutine optimization_get_objective_function(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        character(len=c_char), intent(out) :: val(d + 1)

        type(optimization), pointer :: var
        call c_f_pointer(ptr, var)
        call copy_string_ftoc(var%objective_function, val)
    end subroutine
end module