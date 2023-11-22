module input_format_wrapper
    use kind_parameter, only: i8
    use iso_c_binding
    use datetime_module
    use mod_input_format, only : input_format

    implicit none

    integer(i8), private :: ii
  
    public

contains
  
    subroutine input_format_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(input_format), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine input_format_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(input_format), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine

    subroutine input_format_set_meteo_files(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: val

        type(input_format), pointer :: var

        call c_f_pointer(ptr, var)
    
        if (val == 0) then
            var%meteo_files = .false.
        else
            var%meteo_files = .true.
        endif
    end subroutine
    
    subroutine input_format_get_meteo_files(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: val

        type(input_format), pointer :: var
        call c_f_pointer(ptr, var)
        if (var%meteo_files) then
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
        call var%starting_date%init(var2)
    end subroutine
    
    subroutine input_format_get_starting_date(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(input_format), pointer :: var
        call c_f_pointer(ptr, var)
        if (var%starting_date%date_sec /= huge(ii)) then
            ptr2 = c_loc(var%starting_date%date)
        endif
    end subroutine
    
    subroutine input_format_set_tstep(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: val

        type(input_format), pointer :: var
        call c_f_pointer(ptr, var)
        call var%tstep%init_from_sec(val)
    end subroutine
    
    subroutine input_format_get_tstep(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: val

        type(input_format), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%tstep%delta_sec
    end subroutine
  
end module