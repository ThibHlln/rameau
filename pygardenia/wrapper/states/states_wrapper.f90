module states_wrapper
    use iso_c_binding
    use mod_parameter
    use mod_states

    implicit none
  
    public

contains
  
    subroutine states_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(states), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine states_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(states), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine

    subroutine states_set_h_thornthwaite(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val

        type(states), pointer :: var
        call c_f_pointer(ptr, var)

        var%h_thornthwaite = val
    end subroutine

    subroutine states_get_h_thornthwaite(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val

        type(states), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%h_thornthwaite
    end subroutine

    subroutine states_set_h_progressive(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val

        type(states), pointer :: var
        call c_f_pointer(ptr, var)

        var%h_edijatno = val
    end subroutine

    subroutine states_get_h_progressive(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val

        type(states), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%h_edijatno
    end subroutine

    subroutine states_set_h_transfer(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val

        type(states), pointer :: var
        call c_f_pointer(ptr, var)

        var%h_transfer = val
    end subroutine

    subroutine states_get_h_transfer(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val

        type(states), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%h_transfer
    end subroutine

    subroutine states_set_h_snow(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val

        type(states), pointer :: var
        call c_f_pointer(ptr, var)

        var%h_snow = val
    end subroutine

    subroutine states_get_h_snow(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val

        type(states), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%h_snow
    end subroutine

    subroutine states_set_r_snow(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val

        type(states), pointer :: var
        call c_f_pointer(ptr, var)

        var%r_snow = val
    end subroutine

    subroutine states_get_r_snow(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val

        type(states), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%r_snow
    end subroutine

    subroutine states_get_h_groundwater_size(ptr, d, alloc) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d
        integer(c_int), intent(out) :: alloc

        integer :: ds(1)
        type(states), pointer :: var
        call c_f_pointer(ptr, var)
        if (allocated(var%h_groundwater)) then
            ds = size(var%h_groundwater)
            d = ds(1)
            alloc = 1
        else
            d = 0
            alloc = 0
        endif
    end subroutine

    subroutine states_get_h_groundwater(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        real(c_float), intent(out) :: val(d)

        type(states), pointer :: var
        call c_f_pointer(ptr, var)
        if (allocated(var%h_groundwater)) then
            val = var%h_groundwater
        endif
    end subroutine
  
    subroutine states_set_h_groundwater(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        real(c_float), intent(in) :: val(d)

        type(states), pointer :: var
        call c_f_pointer(ptr, var)
        if (allocated(var%h_groundwater)) deallocate(var%h_groundwater)
        allocate(var%h_groundwater(d))
        var%h_groundwater = val
    end subroutine
end module