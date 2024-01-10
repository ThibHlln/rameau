module groundwater_reservoir_wrapper
    use iso_c_binding
    use mod_groundwater_reservoir, only : groundwater_reservoir
    use mod_parameter, only : parameter
    use mod_overflow

    implicit none
  
    public

contains
  
    subroutine groundwater_reservoir_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(groundwater_reservoir), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine groundwater_reservoir_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(groundwater_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine
  
    subroutine groundwater_reservoir_set_exchanges(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(groundwater_reservoir), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%exchanges = var2
    end subroutine

    subroutine groundwater_reservoir_get_exchanges(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(groundwater_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%exchanges)
    end subroutine

    subroutine groundwater_reservoir_set_halflife_baseflow(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(groundwater_reservoir), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%halflife%tbaseflow = var2
    end subroutine

    subroutine groundwater_reservoir_get_halflife_baseflow(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(groundwater_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%halflife%tbaseflow)
    end subroutine

    subroutine groundwater_reservoir_set_halflife_drainage(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(groundwater_reservoir), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%halflife%tdrain = var2
    end subroutine

    subroutine groundwater_reservoir_get_halflife_drainage(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(groundwater_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%halflife%tdrain)
    end subroutine

    subroutine groundwater_reservoir_set_overflow(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(groundwater_reservoir), pointer :: var
        type(overflow), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%overflow = var2
    end subroutine

    subroutine groundwater_reservoir_get_overflow(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(groundwater_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%overflow)
    end subroutine
end module