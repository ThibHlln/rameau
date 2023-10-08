module wrapper_edijatno_reservoir
    use iso_c_binding
    use mod_edijatno_reservoir, only : edijatno_reservoir
    use mod_parameter, only : parameter

    implicit none
  
    public

contains
  
    subroutine edijatno_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(edijatno_reservoir), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine edijatno_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(edijatno_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine
  
    subroutine edijatno_set_capacity(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(edijatno_reservoir), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%capacity = var2
    end subroutine

    subroutine edijatno_get_capacity(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(edijatno_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%capacity)
    end subroutine

    subroutine edijatno_set_pet_decrease(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: val

        type(edijatno_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        if (val /= 0) then
            var%pet_decrease = .true.
        else
            var%pet_decrease = .false.
        endif
    end subroutine

    subroutine edijatno_get_pet_decrease(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: val

        type(edijatno_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        if (var%pet_decrease) then
            val = 1
        else
            val = 0
        endif
    end subroutine
end module