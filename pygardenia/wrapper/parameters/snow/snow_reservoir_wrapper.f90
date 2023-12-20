module wrapper_snow_reservoir
    use iso_c_binding
    use mod_parameter
    use mod_snow_reservoir
    use mod_degree_day
    use mod_snow_correction

    implicit none
  
    public

contains
  
    subroutine snow_reservoir_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(snow_reservoir), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine snow_reservoir_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(snow_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine
  
    subroutine snow_reservoir_set_retention(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(snow_reservoir), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%max_retention = var2
    end subroutine

    subroutine snow_reservoir_get_retention(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(snow_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%max_retention)
    end subroutine

    subroutine snow_reservoir_set_melting(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(snow_reservoir), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%soil_melting = var2
    end subroutine

    subroutine snow_reservoir_get_melting(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(snow_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%soil_melting)
    end subroutine

    subroutine snow_reservoir_set_degree_day(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(snow_reservoir), pointer :: var
        type(degree_day), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%degree_day = var2
    end subroutine

    subroutine snow_reservoir_get_degree_day(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(snow_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%degree_day)
    end subroutine

    subroutine snow_reservoir_set_correction(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(snow_reservoir), pointer :: var
        type(snow_correction), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%correction = var2
    end subroutine

    subroutine snow_reservoir_get_correction(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(snow_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%correction)
    end subroutine
end module