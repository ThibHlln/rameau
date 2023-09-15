cdef class PumpingReservoir:
    cdef void *_ptr
    cdef bint _alloc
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