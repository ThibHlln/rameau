module simulation_options_wrapper
    use iso_c_binding
    use datetime_module
    use mod_simulation_options
    use mod_utils_strings

    implicit none

    public

contains
    subroutine simulation_options_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(simulation_options), pointer :: var

        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine simulation_options_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(simulation_options), pointer :: var

        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine

    subroutine simulation_options_set_name(ptr, name, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        character(c_char), intent(in) :: name(d+1)

        type(simulation_options), pointer :: var
        call c_f_pointer(ptr, var)
        if (allocated(var%name)) deallocate(var%name)
        allocate(character(d)::var%name)
        call copy_string_ctof(name, var%name)
    end subroutine

    subroutine simulation_options_get_name_size(ptr, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d

        type(simulation_options), pointer :: var
        call c_f_pointer(ptr, var)
        d = len(var%name)
    end subroutine

    subroutine simulation_options_get_name(ptr, name, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        character(c_char), intent(out) :: name(d+1)

        type(simulation_options), pointer :: var
        call c_f_pointer(ptr, var)
        call copy_string_ftoc(var%name, name)
    end subroutine

    subroutine simulation_options_set_default_starting_date(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(simulation_options), pointer :: var
        call c_f_pointer(ptr, var)
        var%starting_date = datetime(1900, 1, 1, 0, 0, 0)
    end subroutine

    subroutine simulation_options_set_starting_date(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(simulation_options), pointer :: var
        type(datetime), pointer :: var1
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        var%starting_date = var1
    end subroutine

    subroutine simulation_options_get_starting_date(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(simulation_options), pointer :: var
        call c_f_pointer(ptr, var)
        ptr1 = c_loc(var%starting_date)
    end subroutine

    subroutine simulation_options_set_spinup_options(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(simulation_options), pointer :: var
        type(spinup_options), pointer :: var1

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        var%spinup_opts = var1
    end subroutine

    subroutine simulation_options_get_spinup_options(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(simulation_options), pointer :: var

        call c_f_pointer(ptr, var)
        ptr1 = c_loc(var%spinup_opts)
    end subroutine
end module