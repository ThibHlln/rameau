cdef class Parameter:
    cdef void *_ptr
    cdef bint _destroy 

cdef extern:
    cdef void parameter_alloc(void *ptr)
    cdef void parameter_dealloc(void *ptr)
    cdef void parameter_set_value(void *ptr, float *val)
    cdef void parameter_get_value(void *ptr, float *val)
    cdef void parameter_set_min(void *ptr, float *val)
    cdef void parameter_get_min(void *ptr, float *val)
    cdef void parameter_set_max(void *ptr, float *val)
    cdef void parameter_get_max(void *ptr, float *val)
    cdef void parameter_set_opti(void *ptr, int *val)
    cdef void parameter_get_opti(void *ptr, int *val)
    cdef void parameter_set_sameas(void *ptr, int *val)
    cdef void parameter_get_sameas(void *ptr, int *val)