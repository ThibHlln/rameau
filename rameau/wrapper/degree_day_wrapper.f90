module wrapper_degree_day
    use iso_c_binding
    use mod_degree_day, only : degree_day
    use mod_parameter, only : parameter

    implicit none
  
    public

contains
  
    subroutine degree_day_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(degree_day), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine degree_day_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(degree_day), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine
  
    subroutine degree_day_set_coefficient(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(degree_day), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%coefficient = var2
    end subroutine

    subroutine degree_day_get_coefficient(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(degree_day), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%coefficient)
    end subroutine

    subroutine degree_day_set_temperature(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(degree_day), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%temperature = var2
    end subroutine

    subroutine degree_day_get_temperature(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(degree_day), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%temperature)
    end subroutine
end module