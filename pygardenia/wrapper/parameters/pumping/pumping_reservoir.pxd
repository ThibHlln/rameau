from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
cdef class PumpingReservoir(_BaseWrapperClass):
    @staticmethod
    cdef PumpingReservoir _no_alloc()

cdef extern from '':
    cdef void pumping_res_alloc(void *ptr)
    cdef void pumping_res_dealloc(void *ptr)
    cdef void pumping_res_get_halflife_rise(void *ptr, void *ptr1)
    cdef void pumping_res_set_halflife_rise(void *ptr, void *ptr1)
    cdef void pumping_res_get_halflife_fall(void *ptr, void *ptr1)
    cdef void pumping_res_set_halflife_fall(void *ptr, void *ptr1)
    cdef void pumping_res_get_coefficient(void *ptr, void *ptr1)
    cdef void pumping_res_set_coefficient(void *ptr, void *ptr1)