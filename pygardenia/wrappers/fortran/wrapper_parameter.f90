module wrapper_parameter
    use iso_c_binding
    use mod_parameter, only : parameter

    implicit none
  
    public

contains
  
    subroutine parameter_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(parameter), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine parameter_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(parameter), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine
  
    subroutine parameter_set_value(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val

        type(parameter), pointer :: var
        call c_f_pointer(ptr, var)

        var%value = val
    end subroutine

    subroutine parameter_get_value(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val

        type(parameter), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%value
    end subroutine

    subroutine parameter_set_min(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val

        type(parameter), pointer :: var
        call c_f_pointer(ptr, var)

        var%min = val
    end subroutine

    subroutine parameter_get_min(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val

        type(parameter), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%min
    end subroutine

    subroutine parameter_set_max(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val

        type(parameter), pointer :: var
        call c_f_pointer(ptr, var)
        var%max = val
    end subroutine

    subroutine parameter_get_max(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val

        type(parameter), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%max
    end subroutine

    subroutine parameter_set_opti(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: val

        type(parameter), pointer :: var
        call c_f_pointer(ptr, var)
        var%opti = val
    end subroutine

    subroutine parameter_get_opti(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: val

        type(parameter), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%opti
    end subroutine

    subroutine parameter_set_sameas(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: val

        type(parameter), pointer :: var
        call c_f_pointer(ptr, var)
        var%sameas = val
    end subroutine

    subroutine parameter_get_sameas(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: val

        type(parameter), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%sameas
    end subroutine

end module