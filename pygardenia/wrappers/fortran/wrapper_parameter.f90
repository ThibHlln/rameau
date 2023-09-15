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

    subroutine parameter_set_lower(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val

        type(parameter), pointer :: var
        call c_f_pointer(ptr, var)

        var%lower = val
    end subroutine

    subroutine parameter_get_lower(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val

        type(parameter), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%lower
    end subroutine

    subroutine parameter_set_upper(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val

        type(parameter), pointer :: var
        call c_f_pointer(ptr, var)
        var%upper = val
    end subroutine

    subroutine parameter_get_upper(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val

        type(parameter), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%upper
    end subroutine

    subroutine parameter_set_opti(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: val

        type(parameter), pointer :: var
        call c_f_pointer(ptr, var)
        if (val /= 0) then
            var%opti = .true.
        else
            var%opti = .false.
        endif
    end subroutine

    subroutine parameter_get_opti(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: val

        type(parameter), pointer :: var
        call c_f_pointer(ptr, var)
        if (var%opti) then
            val = 1
        else
            val = 0
        endif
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