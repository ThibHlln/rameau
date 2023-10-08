
module wrapper_output_control
    use iso_c_binding

    use mod_forecast_output_control
    use mod_criteria
    use mod_member

contains
    subroutine forecast_output_control_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr
        type(forecast_output_control), pointer :: t
        allocate(t)
        ptr = c_loc(t)
    end subroutine
  
    subroutine forecast_output_control_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(forecast_output_control), pointer :: t
        call c_f_pointer(ptr, t)
        deallocate(t)
    end subroutine

    subroutine forecast_output_control_get_dates_size(ptr, d, alloc) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d
        integer(c_int), intent(out) :: alloc
        type(forecast_output_control), pointer :: t
        integer :: ds(1)
        call c_f_pointer(ptr, t)
        if (allocated(t%dates)) then
            ds = shape(t%dates)
            d = ds(1)
            alloc = 1
        else
            d = 0
            alloc = 0
        endif
    end subroutine

    subroutine forecast_output_control_get_dates(ptr, ptr1, d) bind(C)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        type(c_ptr), intent(out), target :: ptr1(d)

        integer :: i
        type(forecast_output_control), pointer :: t
        type(datetime), pointer :: t1(:)

        call c_f_pointer(ptr, t)
        if (allocated(t%dates)) then
            t1(1:d) => t%dates(:)
            do i = 1, d
                ptr1(i) = c_loc(t1(i))
            enddo
        endif
    end subroutine

    subroutine forecast_output_control_get_riverflow_size(ptr, d, alloc) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d
        integer(c_int), intent(out) :: alloc
        type(forecast_output_control), pointer :: t
        integer :: ds(1)
        call c_f_pointer(ptr, t)
        if (allocated(t%riverflow)) then
            ds = shape(t%riverflow)
            d = ds(1)
            alloc = 1
        else
            d = 0
            alloc = 0
        endif
    end subroutine

    subroutine forecast_output_control_get_riverflow(ptr, ptr1, d) bind(C)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        type(c_ptr), intent(out), target :: ptr1(d)

        integer :: i
        type(forecast_output_control), pointer :: t
        type(member), pointer :: t1(:)

        call c_f_pointer(ptr, t)
        if (allocated(t%riverflow)) then
            t1(1:d) => t%riverflow(:)
            do i = 1, d
                ptr1(i) = c_loc(t1(i))
            enddo
        endif
    end subroutine

    subroutine forecast_output_control_get_watertable_size(ptr, d, alloc) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d
        integer(c_int), intent(out) :: alloc
        type(forecast_output_control), pointer :: t
        integer :: ds(1)
        call c_f_pointer(ptr, t)
        if (allocated(t%watertable)) then
            ds = shape(t%watertable)
            d = ds(1)
            alloc = 1
        else
            d = 0
            alloc = 0
        endif
    end subroutine

    subroutine forecast_output_control_get_watertable(ptr, ptr1, d) bind(C)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        type(c_ptr), intent(out), target :: ptr1(d)

        integer :: i
        type(forecast_output_control), pointer :: t
        type(member), pointer :: t1(:)

        call c_f_pointer(ptr, t)
        if (allocated(t%watertable)) then
            t1(1:d) => t%watertable(:)
            do i = 1, d
                ptr1(i) = c_loc(t1(i))
            enddo
        endif
    end subroutine

end module