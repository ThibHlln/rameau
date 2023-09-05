module wrapper_forecast
    use iso_c_binding
    use datetime_module
    use mod_forecast, only : forecast
    use mod_utils_strings

    implicit none
  
    public

contains
  
    subroutine forecast_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(forecast), pointer :: var
        allocate(var)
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
        var%emission_date = datetime(huge(i), 1, 1, 0, 0, 0)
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
end module