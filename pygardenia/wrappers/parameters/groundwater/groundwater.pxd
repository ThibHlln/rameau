from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
cdef class Groundwater(_BaseWrapperClass):
    @staticmethod
    cdef Groundwater _no_alloc()

cdef extern from '':
    cdef void gw_alloc(void *ptr)
    cdef void gw_dealloc(void *ptr)
    cdef void gw_get_baselevel(void *ptr, void *ptr1)
    cdef void gw_set_baselevel(void *ptr, void *ptr1)
    cdef void gw_get_watertable(void *ptr, int *val)
    cdef void gw_set_watertable(void *ptr, int *val)
    cdef void gw_get_weight(void *ptr, float *val)
    cdef void gw_set_weight(void *ptr, float *val)
    cdef void gw_get_reservoir(void *ptr, void *ptr1, int *d)
    cdef void gw_set_reservoir(void *ptr, void *ptr1, int *d)
    cdef void gw_get_storage(void *ptr, void *ptr1)
    cdef void gw_set_storage(void *ptr, void *ptr1)
    cdef void gw_get_reservoir_size(void *ptr, int *d, bint *alloc)
    cdef void gw_get_obslim(void *ptr, float *val)
    cdef void gw_set_obslim(void *ptr, float *val)