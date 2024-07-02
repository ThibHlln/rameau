module river_wrapper
    use iso_c_binding
    use mod_parameter
    use mod_river

    implicit none
  
    public

contains
  
    subroutine river_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(river), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine river_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(river), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine
  
    subroutine river_set_area(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(river), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%area = var2
        var%area%bounds = .false.
    end subroutine

    subroutine river_get_area(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(river), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%area)
    end subroutine

    subroutine river_set_minimum_riverflow(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(river), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%minimum_riverflow = var2
        var%minimum_riverflow%bounds = .false.
    end subroutine

    subroutine river_get_minimum_riverflow(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(river), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%minimum_riverflow)
    end subroutine

    subroutine river_set_concentration(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(river), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%concentration%time = var2
    end subroutine

    subroutine river_get_concentration(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(river), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%concentration%time)
    end subroutine

    subroutine river_set_propagation(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(river), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%propagation%time = var2
    end subroutine

    subroutine river_get_propagation(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(river), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%propagation%time)
    end subroutine

    subroutine river_set_weight(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val

        type(river), pointer :: var
        call c_f_pointer(ptr, var)

        var%weight = val
    end subroutine

    subroutine river_get_weight(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val

        type(river), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%weight
    end subroutine

    subroutine river_set_obslim(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val(2)

        type(river), pointer :: var
        call c_f_pointer(ptr, var)

        if (allocated(var%obslim)) deallocate(var%obslim)
        allocate(var%obslim(2))
        var%obslim = val
    end subroutine

    subroutine river_get_obslim(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val(2)

        type(river), pointer :: var
        call c_f_pointer(ptr, var)
        if (allocated(var%obslim)) then
            val = var%obslim
        endif
    end subroutine

end module