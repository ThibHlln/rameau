cdef class Pumping:
    cdef void *_ptr
    cdef bint _destroy 

cdef extern:
    cdef void pumping_alloc(void *ptr)
    cdef void pumping_dealloc(void *ptr)
    cdef void pumping_get_river(void *ptr, void *ptr1)
    cdef void pumping_set_river(void *ptr, void *ptr1)
    cdef void pumping_get_groundwater(void *ptr, void *ptr1)
    cdef void pumping_set_groundwater(void *ptr, void *ptr1)
