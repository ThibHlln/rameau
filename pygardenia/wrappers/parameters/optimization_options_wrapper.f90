module wrapper_optimization_options
    use kind_parameter, only: i8
    use iso_c_binding
    use datetime_module
    use mod_optimization_options, only : optimization_options
    use mod_utils_strings

    implicit none
  
    integer(i8), private :: ii

    public

contains
  
    subroutine optimization_options_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(optimization_options), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine optimization_options_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(optimization_options), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine

    subroutine optimization_options_set_starting_date(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(optimization_options), pointer :: var
        type(datetime), pointer :: var1
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        call var%starting_date%init(var1)
    end subroutine

    subroutine optimization_options_get_starting_date(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(optimization_options), pointer :: var
        call c_f_pointer(ptr, var)
        if (var%starting_date%date_sec /= huge(ii)) then
            ptr1 = c_loc(var%starting_date%date)
        endif
    end subroutine

    subroutine optimization_options_set_ending_date(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(optimization_options), pointer :: var
        type(datetime), pointer :: var1
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        call var%ending_date%init(var1)
    end subroutine

    subroutine optimization_options_get_ending_date(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(optimization_options), pointer :: var
        call c_f_pointer(ptr, var)
        if (var%ending_date%date_sec /= huge(ii)) then
            ptr1 = c_loc(var%ending_date%date)
        endif
    end subroutine

    subroutine optimization_options_set_transformation(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        character(len=c_char), intent(in) :: val(d + 1)

        type(optimization_options), pointer :: var
        call c_f_pointer(ptr, var)
        if (allocated(var%transformation)) deallocate(var%transformation)
        allocate(character(d)::var%transformation)
        call copy_string_ctof(val, var%transformation)
    end subroutine

    subroutine optimization_options_get_transformation_size(ptr, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d

        type(optimization_options), pointer :: var
        call c_f_pointer(ptr, var)
        d = len(var%transformation)
    end subroutine

    subroutine optimization_options_get_transformation(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        character(len=c_char), intent(out) :: val(d + 1)

        type(optimization_options), pointer :: var
        call c_f_pointer(ptr, var)
        call copy_string_ftoc(var%transformation, val)
    end subroutine

    subroutine optimization_options_set_method(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        character(len=c_char), intent(in) :: val(d + 1)

        type(optimization_options), pointer :: var
        call c_f_pointer(ptr, var)
        if (allocated(var%method)) deallocate(var%method)
        allocate(character(d)::var%method)
        call copy_string_ctof(val, var%method)
    end subroutine

    subroutine optimization_options_get_method_size(ptr, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d

        type(optimization_options), pointer :: var
        call c_f_pointer(ptr, var)
        d = len(var%method)
    end subroutine

    subroutine optimization_options_get_method(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        character(len=c_char), intent(out) :: val(d + 1)

        type(optimization_options), pointer :: var
        call c_f_pointer(ptr, var)
        call copy_string_ftoc(var%method, val)
    end subroutine

    subroutine optimization_options_set_maxit(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: val

        type(optimization_options), pointer :: var
        call c_f_pointer(ptr, var)
        var%maxit = val
    end subroutine

    subroutine optimization_options_get_maxit(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: val

        type(optimization_options), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%maxit
    end subroutine

    subroutine optimization_options_set_objective_function(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        character(len=c_char), intent(in) :: val(d + 1)

        type(optimization_options), pointer :: var
        call c_f_pointer(ptr, var)
        if (allocated(var%objective_function)) deallocate(var%objective_function)
        allocate(character(d)::var%objective_function)
        call copy_string_ctof(val, var%objective_function)
    end subroutine

    subroutine optimization_options_get_objective_function_size(ptr, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d

        type(optimization_options), pointer :: var
        call c_f_pointer(ptr, var)
        d = len(var%objective_function)
    end subroutine

    subroutine optimization_options_get_objective_function(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        character(len=c_char), intent(out) :: val(d + 1)

        type(optimization_options), pointer :: var
        call c_f_pointer(ptr, var)
        call copy_string_ftoc(var%objective_function, val)
    end subroutine

    subroutine optimization_options_get_selected_basins_size(ptr, d, alloc) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d
        integer(c_int), intent(out) :: alloc

        type(optimization_options), pointer :: var

        call c_f_pointer(ptr, var)
        if (allocated(var%selected_basins)) then
            d = size(var%selected_basins)
            alloc = 1
        else
            d = 0
            alloc = 0
        endif
    end subroutine

    subroutine optimization_options_get_selected_basins(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        integer(c_int), intent(out) :: val(d)

        type(optimization_options), pointer :: var

        call c_f_pointer(ptr, var)
        if (allocated(var%selected_basins)) then
            val(:) = var%selected_basins
        endif
    end subroutine

    subroutine optimization_options_set_selected_basins(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        integer(c_int), intent(in) :: val(d)

        type(optimization_options), pointer :: var

        call c_f_pointer(ptr, var)
        if (allocated(var%selected_basins)) deallocate(var%selected_basins)
        allocate(var%selected_basins(d))
        var%selected_basins(:) = val(:)
    end subroutine
end module