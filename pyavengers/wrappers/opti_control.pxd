cdef class OptiControl:
    cdef void *_ptr
    cdef bint _destroy 

cdef extern:
    cdef void opti_control_alloc(void *ptr)
    cdef void opti_control_dealloc(void *ptr)
    cdef void opti_control_get_crit_gw(void *ptr, void *ptr1, int *val)
    cdef void opti_control_get_crit_gw_size(void *ptr, int *val, bint *alloc)
    cdef void opti_control_set_crit_gw(void *ptr, void *ptr1, int *val)
    cdef void opti_control_get_crit_riv(void *ptr, void *ptr1, int *val)
    cdef void opti_control_get_crit_riv_size(void *ptr, int *val, bint *alloc)
    cdef void opti_control_set_crit_riv(void *ptr, void *ptr1, int *val)
