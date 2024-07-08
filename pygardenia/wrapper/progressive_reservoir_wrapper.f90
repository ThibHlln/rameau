module wrapper_edijatno_reservoir
    use iso_c_binding
    use mod_edijatno_reservoir, only : edijatno_reservoir
    use mod_parameter, only : parameter

    implicit none
  
    public

contains
  
    subroutine edijatno_reservoir_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(edijatno_reservoir), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine edijatno_reservoir_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(edijatno_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine
  
    subroutine edijatno_reservoir_set_capacity(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(edijatno_reservoir), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%capacity = var2
    end subroutine

    subroutine edijatno_reservoir_get_capacity(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(edijatno_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%capacity)
    end subroutine

    subroutine edijatno_reservoir_set_pet_decrease(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        logical(c_bool), intent(in) :: val

        type(edijatno_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        var%pet_decrease = val
    end subroutine

    subroutine edijatno_reservoir_get_pet_decrease(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        logical(c_bool), intent(out) :: val

        type(edijatno_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%pet_decrease
    end subroutine

    subroutine edijatno_reservoir_set_sw(ptr, v) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: v

        type(edijatno_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        var%sw = v
    end subroutine

    subroutine edijatno_reservoir_get_sw(ptr, v) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: v

        type(edijatno_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        v = var%sw
    end subroutine

    subroutine edijatno_reservoir_production(ptr, rain, pet, runoff, aet, upet) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: rain
        real(c_float), intent(in) :: pet
        real(c_float), intent(out) :: runoff
        real(c_float), intent(out) :: aet
        real(c_float), intent(out) :: upet

        type(edijatno_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        call var%production(rain, pet, runoff, aet, upet)
    end subroutine
end module