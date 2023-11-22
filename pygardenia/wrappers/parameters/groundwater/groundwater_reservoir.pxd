from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
cdef class GroundwaterReservoir(_BaseWrapperClass):
    @staticmethod
    cdef GroundwaterReservoir _no_alloc()

cdef extern from '':
    cdef void gw_res_alloc(void *ptr)
    cdef void gw_res_dealloc(void *ptr)
    cdef void gw_res_get_halflife_baseflow(void *ptr, void *ptr1)
    cdef void gw_res_set_halflife_baseflow(void *ptr, void *ptr1)
    cdef void gw_res_get_halflife_drainage(void *ptr, void *ptr1)
    cdef void gw_res_set_halflife_drainage(void *ptr, void *ptr1)
    cdef void gw_res_get_exchanges(void *ptr, void *ptr1)
    cdef void gw_res_set_exchanges(void *ptr, void *ptr1)
    cdef void gw_res_get_overflow(void *ptr, void *ptr1)
    cdef void gw_res_set_overflow(void *ptr, void *ptr1)