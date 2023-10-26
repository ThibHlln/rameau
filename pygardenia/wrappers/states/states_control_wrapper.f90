
module states_control_wrapper
    use iso_c_binding
    use mod_parameter
    use mod_states_control
    use mod_utils_strings

    implicit none
  
    public

contains

    subroutine states_control_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(states_control), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine states_control_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(states_control), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine

    subroutine states_control_get_states_size(ptr, d, alloc) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d
        integer(c_int), intent(out) :: alloc

        integer :: ds(1)
        type(states_control), pointer :: var

        call c_f_pointer(ptr, var)
        if (allocated(var%states)) then
            ds = size(var%states)
            d = ds(1)
            alloc = 1
        else
            d = 0
            alloc = 0
        endif
    end subroutine

    subroutine states_control_get_states(ptr, ptr1, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        type(c_ptr), target, intent(out) :: ptr1(d)

        integer :: i
        type(states_control), pointer :: var
        type(states), pointer :: var1(:)

        call c_f_pointer(ptr, var)
        if (allocated(var%states)) then
            var1(1:d) => var%states(:)
            do i=1, d
                ptr1(i) = c_loc(var1(i))
            enddo
        endif
    end subroutine

    subroutine states_control_set_states(ptr, ptr1, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        type(c_ptr), intent(in) :: ptr1(1:d)

        integer :: i
        type(states_control), pointer :: var
        type(states), pointer :: var2

        call c_f_pointer(ptr, var)
        if (allocated(var%states)) deallocate(var%states)
        allocate(var%states(d))
        do i=1, d
            call c_f_pointer(ptr1(i), var2)
            var%states(i) = var2
        enddo
    end subroutine

    subroutine states_control_sub_config_states_from_file(ptr, path, len1) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: len1
        character(kind=c_char), intent(in) :: path(len1 + 1)

        type(states_control), pointer :: var
        character(len=len1) :: var1

        call c_f_pointer(ptr, var)
        call copy_string_ctof(path, var1)
        call var%config_states_from_file(var1)
    end subroutine

end module