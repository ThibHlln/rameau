module wrapper_forecast
    use iso_c_binding
    use datetime_module
    use mod_forecast, only : forecast
    use mod_utils_strings
    use mod_input_format
    use mod_files

    implicit none
  
    public

contains
  
    subroutine forecast_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(forecast), pointer :: var
        allocate(var)
        var%forecast = .false.
        ptr = c_loc(var)
    end subroutine
  
    subroutine forecast_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(forecast), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine

    subroutine forecast_set_default_emission_date(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        integer :: i
        type(forecast), pointer :: var
        call c_f_pointer(ptr, var)
        var%emission_date = datetime(1900, 1, 1, 0, 0, 0)
    end subroutine

  
    subroutine forecast_set_emission_date(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(forecast), pointer :: var
        type(datetime), pointer :: var1
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        var%emission_date = var1
    end subroutine

    subroutine forecast_get_emission_date(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(forecast), pointer :: var
        call c_f_pointer(ptr, var)
        ptr1 = c_loc(var%emission_date)
    end subroutine

    subroutine forecast_set_scope(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: val

        type(forecast), pointer :: var
        call c_f_pointer(ptr, var)

        var%scope = timedelta(seconds=val)
    end subroutine
    
    subroutine forecast_get_scope(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: val

        type(forecast), pointer :: var
        call c_f_pointer(ptr, var)
        val = int(var%scope%total_seconds())
    end subroutine

    subroutine forecast_get_input_format(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(forecast), pointer :: val
        type(input_format), pointer :: val1

        call c_f_pointer(ptr, val)
        ptr1 = c_loc(val%input_fmt)
    end subroutine

    subroutine forecast_set_input_format(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(forecast), pointer :: val
        type(input_format), pointer :: val1

        call c_f_pointer(ptr, val)
        call c_f_pointer(ptr1, val1)
        val%input_fmt = val1
    end subroutine

    subroutine forecast_set_files(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(forecast), pointer :: var
        type(files), pointer :: var1

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        var%files = var1
    end subroutine

    subroutine forecast_get_files(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(forecast), pointer :: var
        type(files), pointer :: var1

        call c_f_pointer(ptr, var)
        var1 => var%files
        ptr1 = c_loc(var1)
    end subroutine

    subroutine forecast_get_year_members_size(ptr, d, alloc) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d
        integer(c_int), intent(out) :: alloc

        type(forecast), pointer :: var

        call c_f_pointer(ptr, var)
        if (allocated(var%year_members)) then
            d = size(var%year_members)
            alloc = 1
        else
            d = 0
            alloc = 0
        endif
    end subroutine

    subroutine forecast_get_year_members(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        integer(c_int), intent(out) :: val(d)

        type(forecast), pointer :: var

        call c_f_pointer(ptr, var)
        val(:) = var%year_members
    end subroutine

    subroutine forecast_set_year_members(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        integer(c_int), intent(in) :: val(d)

        type(forecast), pointer :: var

        call c_f_pointer(ptr, var)
        if (allocated(var%year_members)) deallocate(var%year_members)
        allocate(var%year_members(d))
        var%year_members(:) = val(:)
    end subroutine

end module