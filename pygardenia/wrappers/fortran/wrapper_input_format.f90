module input_format_wrapper
    use iso_c_binding
    use datetime_module
    use mod_input_format, only : input_format

    implicit none
  
    public

contains
  
    subroutine input_format_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(input_format), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine input_format_destroy(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(input_format), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine

    subroutine input_format_set_meteo_files(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: val

        logical :: val2
        type(input_format), pointer :: var
        if (val == 0) then
            val2 = .false.
        else
            val2 = .true.
        endif
        call c_f_pointer(ptr, var)
        var%meteo_files = val2
    end subroutine
    
    subroutine input_format_get_meteo_files(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: val

        logical :: val2
        type(input_format), pointer :: var
        call c_f_pointer(ptr, var)
        val2 = var%meteo_files
        if (val2) then
            val = 1
        else
            val = 0
        endif
    end subroutine

    subroutine input_format_set_starting_date(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(input_format), pointer :: var
        type(datetime), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%starting_date = var2
    end subroutine
    
    subroutine input_format_get_starting_date(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(input_format), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%starting_date)
    end subroutine
    
    subroutine input_format_set_tstep(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: val

        type(input_format), pointer :: var
        call c_f_pointer(ptr, var)

        var%tstep = timedelta(seconds=val)
    end subroutine
    
    subroutine input_format_get_tstep(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: val

        type(input_format), pointer :: var
        call c_f_pointer(ptr, var)
        val = int(var%tstep%total_seconds())
    end subroutine
  
end module