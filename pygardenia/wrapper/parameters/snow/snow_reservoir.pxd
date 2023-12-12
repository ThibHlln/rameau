from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
cdef class SnowReservoir(_BaseWrapperClass):
    @staticmethod
    cdef SnowReservoir _no_alloc()

cdef extern from '':
    cdef void snow_res_alloc(void *ptr)
    cdef void snow_res_dealloc(void *ptr)
    cdef void snow_res_get_retention(void *ptr, void *ptr1)
    cdef void snow_res_set_retention(void *ptr, void *ptr1)
    cdef void snow_res_get_melting(void *ptr, void *ptr1)
    cdef void snow_res_set_melting(void *ptr, void *ptr1)
    cdef void snow_res_get_degree_day(void *ptr, void *ptr1)
    cdef void snow_res_set_degree_day(void *ptr, void *ptr1)
    cdef void snow_res_get_correction(void *ptr, void *ptr1)
    cdef void snow_res_set_correction(void *ptr, void *ptr1)