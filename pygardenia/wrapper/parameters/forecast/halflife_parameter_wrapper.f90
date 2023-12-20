module wrapper_halflife_parameter
    use iso_c_binding
    use mod_halflife_parameter, only : halflife_parameter
    use mod_parameter, only : parameter

    implicit none
  
    public

contains
  
    subroutine halflife_parameter_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(halflife_parameter), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine halflife_parameter_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(halflife_parameter), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine
  
    subroutine halflife_parameter_set_halflife(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val

        type(halflife_parameter), pointer :: var
        call c_f_pointer(ptr, var)
        var%halflife = val
    end subroutine

    subroutine halflife_parameter_get_halflife(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val

        type(halflife_parameter), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%halflife
    end subroutine
end module