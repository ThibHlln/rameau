module wrapper_criteria
    use iso_c_binding
    use mod_criteria

contains
    subroutine criteria_groundwater_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr
        type(criteria_groundwater), pointer :: t
        allocate(t)
        ptr = c_loc(t)
    end subroutine
  
    subroutine criteria_groundwater_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(criteria_groundwater), pointer :: t
        call c_f_pointer(ptr, t)
        deallocate(t)
    end subroutine

    subroutine criteria_groundwater_get_nash(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val
        type(criteria_groundwater), pointer :: t
        call c_f_pointer(ptr, t)
        val = t%nash
    end subroutine

    subroutine criteria_groundwater_set_nash(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val
        type(criteria_groundwater), pointer :: t
        call c_f_pointer(ptr, t)
        t%nash = val
    end subroutine

    subroutine criteria_riverflow_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr
        type(criteria_riverflow), pointer :: t
        allocate(t)
        ptr = c_loc(t)
    end subroutine
  
    subroutine criteria_riverflow_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(criteria_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        deallocate(t)
    end subroutine

    subroutine criteria_riverflow_get_nash(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val
        type(criteria_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        val = t%nash
    end subroutine

    subroutine criteria_riverflow_set_nash(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val
        type(criteria_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        t%nash = val
    end subroutine

    subroutine criteria_riverflow_get_kge(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val
        type(criteria_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        val = t%kge
    end subroutine

    subroutine criteria_riverflow_set_kge(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val
        type(criteria_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        t%kge = val
    end subroutine

    subroutine criteria_riverflow_get_kge_2012(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val
        type(criteria_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        val = t%kge_2012
    end subroutine

    subroutine criteria_riverflow_set_kge_2012(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val
        type(criteria_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        t%kge_2012 = val
    end subroutine

    subroutine criteria_riverflow_get_nash_sqrt(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val
        type(criteria_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        val = t%nash_sqrt
    end subroutine

    subroutine criteria_riverflow_set_nash_sqrt(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val
        type(criteria_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        t%nash_sqrt = val
    end subroutine

    subroutine criteria_riverflow_get_kge_sqrt(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val
        type(criteria_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        val = t%kge_sqrt
    end subroutine

    subroutine criteria_riverflow_set_kge_sqrt(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val
        type(criteria_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        t%kge_sqrt = val
    end subroutine

    subroutine criteria_riverflow_get_kge_2012_sqrt(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val
        type(criteria_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        val = t%kge_2012_sqrt
    end subroutine

    subroutine criteria_riverflow_set_kge_2012_sqrt(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val
        type(criteria_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        t%kge_2012_sqrt = val
    end subroutine

    subroutine criteria_riverflow_get_ratio(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val
        type(criteria_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        val = t%ratio
    end subroutine

    subroutine criteria_riverflow_get_nash_log(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val
        type(criteria_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        val = t%nash_log
    end subroutine

    subroutine criteria_riverflow_set_nash_log(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val
        type(criteria_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        t%nash_log = val
    end subroutine

    subroutine criteria_riverflow_get_kge_log(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val
        type(criteria_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        val = t%kge_log
    end subroutine

    subroutine criteria_riverflow_set_kge_log(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val
        type(criteria_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        t%kge_log = val
    end subroutine

    subroutine criteria_riverflow_get_kge_2012_log(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val
        type(criteria_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        val = t%kge_2012_log
    end subroutine

    subroutine criteria_riverflow_set_kge_2012_log(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val
        type(criteria_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        t%kge_2012_log = val
    end subroutine

    subroutine criteria_riverflow_set_ratio(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val
        type(criteria_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        t%ratio = val
    end subroutine

end module wrapper_criteria