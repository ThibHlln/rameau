module wrapper_forecast_parameter
    use iso_c_binding
    use mod_forecast_parameter, only : forecast_parameter
    use mod_parameter, only : parameter
    use datetime_module

    implicit none
  
    public

contains
  
    subroutine forecast_parameter_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(forecast_parameter), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine forecast_parameter_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(forecast_parameter), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine
  
    subroutine forecast_parameter_set_halflife(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val

        type(forecast_parameter), pointer :: var
        call c_f_pointer(ptr, var)
        var%halflife = val
    end subroutine

    subroutine forecast_parameter_get_halflife(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val

        type(forecast_parameter), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%halflife
    end subroutine

    subroutine forecast_parameter_set_kalman_date(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(forecast_parameter), pointer :: var
        type(datetime), pointer :: var1
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        call var%kalman_date%init(var1)
    end subroutine

    subroutine forecast_parameter_get_kalman_date(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(forecast_parameter), pointer :: var
        call c_f_pointer(ptr, var)
        ptr1 = c_loc(var%kalman_date%date)
    end subroutine
end module