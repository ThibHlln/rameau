module wrapper_halflife_correction
    use iso_c_binding
    use mod_halflife_correction, only : halflife_correction
    use mod_halflife_parameter, only : halflife_parameter
    use mod_parameter, only : parameter

    implicit none
  
    public

contains
  
    subroutine halflife_correction_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(halflife_correction), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine halflife_correction_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(halflife_correction), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine
  
    subroutine halflife_correction_set_river(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(halflife_correction), pointer :: var
        type(halflife_parameter), pointer :: var1

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        var%river = var1
    end subroutine

    subroutine halflife_correction_get_river(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(halflife_correction), pointer :: var

        call c_f_pointer(ptr, var)
        ptr1 = c_loc(var%river)
    end subroutine

    subroutine halflife_correction_set_groundwater(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(halflife_correction), pointer :: var
        type(halflife_parameter), pointer :: var1

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        var%groundwater = var1
    end subroutine

    subroutine halflife_correction_get_groundwater(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(halflife_correction), pointer :: var

        call c_f_pointer(ptr, var)
        ptr1 = c_loc(var%groundwater)
    end subroutine
end module