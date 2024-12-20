module wrapper_snow_correction
    use iso_c_binding
    use mod_snow_correction, only : snow_correction
    use mod_parameter, only : parameter

    implicit none
  
    public

contains
  
    subroutine snow_correction_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(snow_correction), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine snow_correction_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(snow_correction), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine
  
    subroutine snow_correction_set_rainfall(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(snow_correction), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%rainfall_melting = var2
    end subroutine

    subroutine snow_correction_get_rainfall(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(snow_correction), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%rainfall_melting)
    end subroutine

    subroutine snow_correction_set_pet(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(snow_correction), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%evaporation = var2
    end subroutine

    subroutine snow_correction_get_pet(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(snow_correction), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%evaporation)
    end subroutine

    subroutine snow_correction_set_temperature(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(snow_correction), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%temperature = var2
    end subroutine

    subroutine snow_correction_get_temperature(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(snow_correction), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%temperature)
    end subroutine
end module