module overflow_wrapper
    use iso_c_binding
    use mod_overflow, only : overflow
    use mod_parameter, only : parameter
    use mod_utils_strings

    implicit none
  
    public

contains
  
    subroutine overflow_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(overflow), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine overflow_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(overflow), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine
  
    subroutine overflow_set_halflife(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(overflow), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%halflife%time = var2
    end subroutine

    subroutine overflow_get_halflife(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(overflow), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%halflife%time)
    end subroutine

    subroutine overflow_set_threshold(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(overflow), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%threshold = var2
    end subroutine

    subroutine overflow_get_threshold(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(overflow), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%threshold)
    end subroutine

    subroutine overflow_set_loss(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        character(kind=c_char), intent(in) :: val(20 + 1)

        type(overflow), pointer :: var
        call c_f_pointer(ptr, var)
        call copy_string_ctof(val, var%loss)
    end subroutine

    subroutine overflow_get_loss(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        character(kind=c_char), intent(out) :: val(20 + 1)

        type(overflow), pointer :: var
        call c_f_pointer(ptr, var)
        call copy_string_ftoc(var%loss, val)
    end subroutine
end module