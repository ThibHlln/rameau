module spinup_options_wrapper
    use iso_c_binding
    use datetime_module
    use mod_spinup_options

    implicit none

    public

contains
    subroutine spinup_options_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(spinup_options), pointer :: var

        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine spinup_options_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(spinup_options), pointer :: var

        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine

    subroutine spinup_options_set_cycles(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: val

        type(spinup_options), pointer :: var
        call c_f_pointer(ptr, var)
        var%cycles = val
    end subroutine

    subroutine spinup_options_get_cycles(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: val

        type(spinup_options), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%cycles
    end subroutine


    subroutine spinup_options_set_default_starting_date(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(spinup_options), pointer :: var
        call c_f_pointer(ptr, var)
        var%starting_date = datetime(1900, 1, 1, 0, 0, 0)
    end subroutine

    subroutine spinup_options_set_starting_date(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(spinup_options), pointer :: var
        type(datetime), pointer :: var1
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        var%starting_date = var1
    end subroutine

    subroutine spinup_options_get_starting_date(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(spinup_options), pointer :: var
        call c_f_pointer(ptr, var)
        ptr1 = c_loc(var%starting_date)
    end subroutine

    subroutine spinup_options_set_default_ending_date(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(spinup_options), pointer :: var
        call c_f_pointer(ptr, var)
        var%ending_date = datetime(1900, 1, 1, 0, 0, 0)
    end subroutine

    subroutine spinup_options_set_ending_date(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(spinup_options), pointer :: var
        type(datetime), pointer :: var1

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        var%ending_date = var1
    end subroutine

    subroutine spinup_options_get_ending_date(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(spinup_options), pointer :: var

        call c_f_pointer(ptr, var)
        ptr1 = c_loc(var%ending_date)
    end subroutine
end module