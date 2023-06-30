module wrapper_outputs_control
    use iso_c_binding

    use datetime_module

    use mod_output
    use mod_outputs_control
    use mod_criteria

contains
    subroutine outputs_control_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr
        type(output_control), pointer :: t
        allocate(t)
        ptr = c_loc(t)
    end subroutine
  
    subroutine outputs_control_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(output_control), pointer :: t
        call c_f_pointer(ptr, t)
        deallocate(t)
    end subroutine

    subroutine outputs_control_get_dates_size(ptr, d, alloc) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d
        logical(c_bool), intent(out) :: alloc
        type(output_control), pointer :: t
        integer :: ds(1)
        call c_f_pointer(ptr, t)
        if (allocated(t%dates)) then
            ds = shape(t%dates)
            d = ds(1)
            alloc = .true.
        else
            d = 0
            alloc = .false.
        endif
    end subroutine

    subroutine outputs_control_get_dates(ptr, ptr1, d) bind(C)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        type(c_ptr), intent(out), target :: ptr1(d)

        integer :: i
        type(output_control), pointer :: t
        type(datetime), pointer :: t1(:)

        call c_f_pointer(ptr, t)
        t1(1:d) => t%dates(:)
        do i = 1, d
            ptr1(i) = c_loc(t1(i))
        enddo
    end subroutine

    subroutine outputs_control_get_crit_gw(ptr, ptr1, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int64_t), intent(in) :: d
        type(c_ptr), intent(out), target :: ptr1(d)

        integer :: i
        type(output_control), pointer :: t
        type(criteria_groundwater), pointer :: t1(:)

        call c_f_pointer(ptr, t)
        t1(1:d) => t%crit_gw(:)
        do i = 1, d
            ptr1(i) = c_loc(t1(i))
        enddo
    end subroutine
    
    subroutine outputs_control_get_crit_gw_size(ptr, d, alloc) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d
        logical(c_bool), intent(out) :: alloc
        type(output_control), pointer :: t
        integer :: ds(1)
        call c_f_pointer(ptr, t)
        if (allocated(t%crit_gw)) then
            ds = shape(t%crit_gw)
            d = ds(1)
            alloc = .true.
        else
            d = 0
            alloc = .false.
        endif
    end subroutine

    subroutine outputs_control_get_crit_riv(ptr, ptr1, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int64_t), intent(in) :: d
        type(c_ptr), intent(out), target :: ptr1(d)
        integer :: i
        type(output_control), pointer :: t
        type(criteria_riverflow), pointer :: t1(:)
        call c_f_pointer(ptr, t)
        t1(1:d) => t%crit_river(:)
        do i = 1, d
            ptr1(i) = c_loc(t1(i))
        enddo
    end subroutine
    
    subroutine outputs_control_get_crit_riv_size(ptr, d, alloc) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d
        logical(c_bool), intent(out) :: alloc
        type(output_control), pointer :: t
        integer :: ds(1)
        call c_f_pointer(ptr, t)
        if (allocated(t%crit_river)) then
            ds = shape(t%crit_river)
            d = ds(1)
            alloc = .true.
        else
            d = 0
            alloc = .false.
        endif
    end subroutine

    subroutine outputs_control_get_riverflow(ptr, ptr1) bind(C)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out), target :: ptr1
        type(output_control), pointer :: t
        type(output), pointer :: t1
        call c_f_pointer(ptr, t)
        t1 => t%riverflow
        ptr1 = c_loc(t1)
    end subroutine

    subroutine outputs_control_get_watertable(ptr, ptr1) bind(C)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out), target :: ptr1
        type(output_control), pointer :: t
        type(output), pointer :: t1
        call c_f_pointer(ptr, t)
        t1 => t%watertable
        ptr1 = c_loc(t1)
    end subroutine

    subroutine outputs_control_get_forecast_results_size(ptr, arr_size, alloc) bind(C)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: arr_size(4)
        logical(c_bool), intent(out) :: alloc
        type(output_control), pointer :: t
        call c_f_pointer(ptr, t)
        if (allocated(t%forecast_results)) then
            arr_size = shape(t%forecast_results)
            alloc = .true.
        else
            arr_size = 0
            alloc = .false.
        endif
    end subroutine
  
    subroutine outputs_control_get_forecast_results(ptr, d, arr) bind(C)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d(4)
        real(c_float), intent(out) :: arr(d(1), d(2), d(3), d(4))
        type(output_control), pointer :: t
        call c_f_pointer(ptr, t)
        arr = t%forecast_results
    end subroutine
end module wrapper_outputs_control