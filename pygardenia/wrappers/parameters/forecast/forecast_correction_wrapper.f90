module wrapper_forecast_correction
    use iso_c_binding
    use mod_forecast_correction, only : forecast_correction
    use mod_parameter, only : parameter

    implicit none
  
    public

contains
  
    subroutine forecast_correction_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(forecast_correction), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine forecast_correction_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(forecast_correction), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine
  
    subroutine forecast_correction_set_halflife(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val

        type(forecast_correction), pointer :: var
        call c_f_pointer(ptr, var)
        var%halflife = val
    end subroutine

    subroutine forecast_correction_get_halflife(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val

        type(forecast_correction), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%halflife
    end subroutine
end module