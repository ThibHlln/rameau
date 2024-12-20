module wrapper_pumping
    use iso_c_binding
    use mod_pumping_reservoir
    use mod_pumping, only : pumping
    use mod_parameter, only : parameter

    implicit none
  
    public

contains
  
    subroutine pumping_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(pumping), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine pumping_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(pumping), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine
  
    subroutine pumping_set_river(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(pumping), pointer :: var
        type(pumping_reservoir), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%river = var2
    end subroutine

    subroutine pumping_get_river(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(pumping), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%river)
    end subroutine

    subroutine pumping_set_groundwater(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(pumping), pointer :: var
        type(pumping_reservoir), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%gw = var2
    end subroutine

    subroutine pumping_get_groundwater(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(pumping), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%gw)
    end subroutine
end module