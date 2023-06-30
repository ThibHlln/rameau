cdef class OutputsControl:
    cdef void *_ptr
    cdef bint _destroy 

cdef extern:
    cdef void outputs_control_alloc(void *ptr)
    cdef void outputs_control_dealloc(void *ptr)
    cdef void outputs_control_get_dates_size(void *ptr, int *val, bint *alloc)
    cdef void outputs_control_get_dates(void *ptr, void *ptr1, int *val)
    cdef void outputs_control_get_crit_gw_size(void *ptr, int *val, bint *alloc)
    cdef void outputs_control_get_crit_gw(void *ptr, void *ptr1, int *val)
    cdef void outputs_control_get_crit_riv_size(void *ptr, int *val, bint *alloc)
    cdef void outputs_control_get_crit_riv(void *ptr, void *ptr1, int *val)
    cdef void outputs_control_get_riverflow(void *ptr, void *ptr1)
    cdef void outputs_control_get_watertable(void *ptr, void *ptr1)
    cdef void outputs_control_get_forecast_results_size(void *ptr, int *val, bint *alloc)
    cdef void outputs_control_get_forecast_results(void *ptr, int *val, float *var)
