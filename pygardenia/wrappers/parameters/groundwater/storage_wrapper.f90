module storage_wrapper
    use iso_c_binding
    use mod_parameter
    use mod_storage

    implicit none
  
    public

contains
  
    subroutine storage_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(storage), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine storage_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(storage), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine
  
    subroutine storage_set_coefficient(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(storage), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%coefficient = var2
    end subroutine

    subroutine storage_get_coefficient(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(storage), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%coefficient)
    end subroutine

    subroutine storage_set_regression(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: val

        type(storage), pointer :: var
        call c_f_pointer(ptr, var)
        if (val /= 0) then
            var%regression = .true.
        else
            var%regression = .false.
        endif
    end subroutine

    subroutine storage_get_regression(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: val

        type(storage), pointer :: var
        call c_f_pointer(ptr, var)
        if (var%regression) then
            val = 1
        else
            val = 0
        endif
    end subroutine
end module