module wrapper_correction
    use iso_c_binding
    use mod_correction, only : correction
    use mod_parameter, only : parameter

    implicit none
  
    public

contains
  
    subroutine correction_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(correction), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine correction_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(correction), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine
  
    subroutine correction_set_rainfall(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(correction), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%rainfall = var2
    end subroutine

    subroutine correction_get_rainfall(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(correction), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%rainfall)
    end subroutine

    subroutine correction_set_pet(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(correction), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%pet = var2
    end subroutine

    subroutine correction_get_pet(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(correction), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%pet)
    end subroutine

    subroutine correction_set_area(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(correction), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        print*, "set area"
        var%area = var2
    end subroutine

    subroutine correction_get_area(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(correction), pointer :: var
        call c_f_pointer(ptr, var)
        print*, "get area"
        ptr2 = c_loc(var%area)
    end subroutine
end module