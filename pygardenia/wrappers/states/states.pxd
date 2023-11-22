from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
cdef class States(_BaseWrapperClass):
    @staticmethod
    cdef States _no_alloc()

cdef extern from '':
    cdef void states_alloc(void *ptr)
    cdef void states_dealloc(void *ptr)
    cdef void states_get_h_thornthwaite(void *ptr, float *val)
    cdef void states_set_h_thornthwaite(void *ptr, float *val)
    cdef void states_get_h_progressive(void *ptr, float *val)
    cdef void states_set_h_progressive(void *ptr, float *val)
    cdef void states_get_h_transfer(void *ptr, float *val)
    cdef void states_set_h_transfer(void *ptr, float *val)
    cdef void states_get_h_snow(void *ptr, float *val)
    cdef void states_set_h_snow(void *ptr, float *val)
    cdef void states_get_r_snow(void *ptr, float *val)
    cdef void states_set_r_snow(void *ptr, float *val)
    cdef void states_get_h_groundwater_size(void *ptr, int *d, bint *alloc)
    cdef void states_get_h_groundwater(void *ptr, float *val, int *d)
    cdef void states_set_h_groundwater(void *ptr, float *val, int *d)