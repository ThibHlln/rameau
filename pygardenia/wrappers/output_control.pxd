cdef class OutputControl:
    cdef void *_ptr
    cdef bint _alloc
    @staticmethod
    cdef OutputControl _no_alloc()

cdef extern from '':
    cdef void output_control_alloc(void *ptr)
    cdef void output_control_dealloc(void *ptr)
    cdef void output_control_get_dates_size(void *ptr, int *val, bint *alloc)
    cdef void output_control_get_dates(void *ptr, void *ptr1, int *val)
    cdef void output_control_get_crit_gw_size(void *ptr, int *val, bint *alloc)
    cdef void output_control_get_crit_gw(void *ptr, void *ptr1, int *val)
    cdef void output_control_get_crit_riv_size(void *ptr, int *val, bint *alloc)
    cdef void output_control_get_crit_riv(void *ptr, void *ptr1, int *val)
    cdef void output_control_get_crit_opti_gw_size(void *ptr, int *val, bint *alloc)
    cdef void output_control_get_crit_opti_gw(void *ptr, void *ptr1, int *val)
    cdef void output_control_get_crit_opti_riv_size(void *ptr, int *val, bint *alloc)
    cdef void output_control_get_crit_opti_riv(void *ptr, void *ptr1, int *val)
    cdef void output_control_get_riverflow(void *ptr, void *ptr1)
    cdef void output_control_get_watertable(void *ptr, void *ptr1)
    cdef void output_control_get_forecast_results_size(void *ptr, int *val, bint *alloc)
    cdef void output_control_get_forecast_results(void *ptr, int *val, float *var)
