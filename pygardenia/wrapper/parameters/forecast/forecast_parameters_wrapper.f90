module wrapper_forecast_parameters
    use iso_c_binding
    use mod_forecast_parameters, only : forecast_parameters
    use mod_forecast_correction, only : forecast_correction
    use mod_parameter, only : parameter

    implicit none
  
    public

contains
  
    subroutine forecast_parameters_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(forecast_parameters), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine forecast_parameters_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(forecast_parameters), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine
  
    subroutine forecast_parameters_set_river(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(forecast_parameters), pointer :: var
        type(forecast_correction), pointer :: var1

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        var%river = var1
    end subroutine

    subroutine forecast_parameters_get_river(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(forecast_parameters), pointer :: var

        call c_f_pointer(ptr, var)
        ptr1 = c_loc(var%river)
    end subroutine

    subroutine forecast_parameters_set_groundwater(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(forecast_parameters), pointer :: var
        type(forecast_correction), pointer :: var1

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        var%groundwater = var1
    end subroutine

    subroutine forecast_parameters_get_groundwater(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(forecast_parameters), pointer :: var

        call c_f_pointer(ptr, var)
        ptr1 = c_loc(var%groundwater)
    end subroutine
end module