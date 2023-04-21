module wrapper_opti_control
    use iso_c_binding
    use mod_opti_control
    use mod_criteria

contains
    subroutine opti_control_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr
        type(opti_control), pointer :: t
        allocate(t)
        ptr = c_loc(t)
    end subroutine
  
    subroutine opti_control_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(opti_control), pointer :: t
        call c_f_pointer(ptr, t)
        deallocate(t)
    end subroutine

    subroutine opti_control_get_crit_gw(ptr, ptr1, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int64_t), intent(in) :: d
        type(c_ptr), intent(out), target :: ptr1(d)
        integer :: i
        type(opti_control), pointer :: t
        type(criteria_groundwater), pointer :: t1(:)
        call c_f_pointer(ptr, t)
        if (allocated(t%crit_gw)) then
            t1(1:3) => t%crit_gw
            do i = 1, d
                ptr1(i) = c_loc(t1(i))
            enddo
        endif
    end subroutine
    
    subroutine opti_control_get_crit_gw_size(ptr, d, alloc) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d
        logical(c_bool), intent(out) :: alloc
        type(opti_control), pointer :: t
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

    subroutine opti_control_set_crit_gw(ptr, ptr1, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int64_t), intent(in) :: d
        type(c_ptr), intent(in) :: ptr1(d)
        type(opti_control), pointer :: t
        type(criteria_groundwater), pointer :: t1
        type(criteria_groundwater), pointer :: t2(:)
        call c_f_pointer(ptr, t)
        if (allocated(t%crit_gw)) deallocate(t%crit_gw)
        allocate(t%crit_gw(d))
        t2(1:d) => t%crit_gw(1:d)
        do i = 1, d
          call c_f_pointer(ptr1(i), t1)
          t2(i) = t1
        enddo
    end subroutine

    subroutine opti_control_get_crit_riv(ptr, ptr1, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int64_t), intent(in) :: d
        type(c_ptr), intent(out), target :: ptr1(d)
        integer :: i
        type(opti_control), pointer :: t
        type(criteria_riverflow), pointer :: t1(:)
        call c_f_pointer(ptr, t)
        if (allocated(t%crit_river)) then
            t1(1:3) => t%crit_river
            do i = 1, d
                ptr1(i) = c_loc(t1(i))
            enddo
        endif
    end subroutine
    
    subroutine opti_control_get_crit_riv_size(ptr, d, alloc) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d
        logical(c_bool), intent(out) :: alloc
        type(opti_control), pointer :: t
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

    subroutine opti_control_set_crit_riv(ptr, ptr1, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int64_t), intent(in) :: d
        type(c_ptr), intent(in) :: ptr1(d)
        type(opti_control), pointer :: t
        type(criteria_riverflow), pointer :: t1
        type(criteria_riverflow), pointer :: t2(:)
        call c_f_pointer(ptr, t)
        if (allocated(t%crit_river)) deallocate(t%crit_river)
        allocate(t%crit_river(d))
        t2(1:d) => t%crit_river(1:d)
        do i = 1, d
          call c_f_pointer(ptr1(i), t1)
          t2(i) = t1
        enddo
    end subroutine
  
end module wrapper_opti_control