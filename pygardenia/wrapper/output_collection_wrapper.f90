module wrapper_outputs_control
    use iso_c_binding

    use datetime_module

    use mod_output
    use mod_output_collection
    use mod_states_collection
    use mod_metrics

contains
    subroutine output_collection_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr
        type(output_collection), pointer :: t
        allocate(t)
        ptr = c_loc(t)
    end subroutine
  
    subroutine output_collection_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(output_collection), pointer :: t
        call c_f_pointer(ptr, t)
        deallocate(t)
    end subroutine

    subroutine output_collection_get_dates_size(ptr, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d
        type(output_collection), pointer :: t
        integer :: ds(1)
        call c_f_pointer(ptr, t)
        if (allocated(t%dates)) then
            ds = shape(t%dates)
            d = ds(1)
        else
            d = 0
        endif
    end subroutine

    subroutine output_collection_get_dates(ptr, ptr1, d) bind(C)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        type(c_ptr), intent(out), target :: ptr1(d)

        integer :: i
        type(output_collection), pointer :: t
        type(datetime), pointer :: t1(:)

        call c_f_pointer(ptr, t)
        if (allocated(t%dates)) then
            t1(1:d) => t%dates(:)
            do i = 1, d
                ptr1(i) = c_loc(t1(i))
            enddo
        endif
    end subroutine

    subroutine output_collection_get_metrics_gw(ptr, ptr1, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        type(c_ptr), intent(out), target :: ptr1(d)

        integer :: i
        type(output_collection), pointer :: t
        type(metrics_groundwater), pointer :: t1(:)

        call c_f_pointer(ptr, t)
        if (allocated(t%metrics_gw)) then
            t1(1:d) => t%metrics_gw(:)
            do i = 1, d
                ptr1(i) = c_loc(t1(i))
            enddo
        endif
    end subroutine
    
    subroutine output_collection_get_metrics_gw_size(ptr, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d
        type(output_collection), pointer :: t
        integer :: ds(1)
        call c_f_pointer(ptr, t)
        if (allocated(t%metrics_gw)) then
            ds = shape(t%metrics_gw)
            d = ds(1)
        else
            d = 0
        endif
    end subroutine

    subroutine output_collection_get_metrics_riv(ptr, ptr1, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        type(c_ptr), intent(out), target :: ptr1(d)
        integer :: i
        type(output_collection), pointer :: t
        type(metrics_riverflow), pointer :: t1(:)
        call c_f_pointer(ptr, t)
        if (allocated(t%metrics_river)) then
            t1(1:d) => t%metrics_river(:)
            do i = 1, d
                ptr1(i) = c_loc(t1(i))
            enddo
        endif
    end subroutine
    
    subroutine output_collection_get_metrics_riv_size(ptr, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d
        type(output_collection), pointer :: t
        integer :: ds(1)
        call c_f_pointer(ptr, t)
        if (allocated(t%metrics_river)) then
            ds = shape(t%metrics_river)
            d = ds(1)
        else
            d = 0
        endif
    end subroutine

    subroutine output_collection_get_metrics_opti_gw(ptr, ptr1, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        type(c_ptr), intent(out), target :: ptr1(d)

        integer :: i
        type(output_collection), pointer :: t
        type(metrics_groundwater), pointer :: t1(:)

        call c_f_pointer(ptr, t)
        if (allocated(t%metrics_opti_gw)) then
            t1(1:d) => t%metrics_opti_gw(:)
            do i = 1, d
                ptr1(i) = c_loc(t1(i))
            enddo
        endif
    end subroutine
    
    subroutine output_collection_get_metrics_opti_gw_size(ptr, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d
        type(output_collection), pointer :: t
        integer :: ds(1)
        call c_f_pointer(ptr, t)
        if (allocated(t%metrics_opti_gw)) then
            ds = shape(t%metrics_opti_gw)
            d = ds(1)
        else
            d = 0
        endif
    end subroutine

    subroutine output_collection_get_metrics_opti_riv(ptr, ptr1, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        type(c_ptr), intent(out), target :: ptr1(d)
        integer :: i
        type(output_collection), pointer :: t
        type(metrics_riverflow), pointer :: t1(:)
        call c_f_pointer(ptr, t)
        if (allocated(t%metrics_opti_river)) then
            t1(1:d) => t%metrics_opti_river(:)
            do i = 1, d
                ptr1(i) = c_loc(t1(i))
            enddo
        endif
    end subroutine
    
    subroutine output_collection_get_metrics_opti_riv_size(ptr, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d
        type(output_collection), pointer :: t
        integer :: ds(1)
        call c_f_pointer(ptr, t)
        if (allocated(t%metrics_opti_river)) then
            ds = shape(t%metrics_opti_river)
            d = ds(1)
        else
            d = 0
        endif
    end subroutine

    subroutine output_collection_get_riverflow(ptr, ptr1) bind(C)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out), target :: ptr1
        type(output_collection), pointer :: t
        type(output), pointer :: t1
        call c_f_pointer(ptr, t)
        t1 => t%riverflow
        ptr1 = c_loc(t1)
    end subroutine

    subroutine output_collection_get_watertable(ptr, ptr1) bind(C)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out), target :: ptr1
        type(output_collection), pointer :: t
        type(output), pointer :: t1
        call c_f_pointer(ptr, t)
        t1 => t%watertable
        ptr1 = c_loc(t1)
    end subroutine

    subroutine output_collection_get_final_states(ptr, ptr1) bind(C)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out), target :: ptr1
        type(output_collection), pointer :: t
        type(states_collection), pointer :: t1
        call c_f_pointer(ptr, t)
        t1 => t%final_states
        ptr1 = c_loc(t1)
    end subroutine
end module wrapper_outputs_control