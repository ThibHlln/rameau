from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
cdef class Parameter(_BaseWrapperClass):
    @staticmethod
    cdef Parameter _no_alloc()

cdef extern from '':
    cdef void parameter_alloc(void *ptr)
    cdef void parameter_dealloc(void *ptr)
    cdef void parameter_set_value(void *ptr, float *val)
    cdef void parameter_get_value(void *ptr, float *val)
    cdef void parameter_set_lower(void *ptr, float *val)
    cdef void parameter_get_lower(void *ptr, float *val)
    cdef void parameter_set_upper(void *ptr, float *val)
    cdef void parameter_get_upper(void *ptr, float *val)
    cdef void parameter_set_opti(void *ptr, bint *val)
    cdef void parameter_get_opti(void *ptr, bint *val)
    cdef void parameter_set_sameas(void *ptr, int *val)
    cdef void parameter_get_sameas(void *ptr, int *val)