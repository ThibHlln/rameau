cdef class Correction:
    cdef void *_ptr
    cdef bint _destroy 

cdef extern:
    cdef void correction_alloc(void *ptr)
    cdef void correction_dealloc(void *ptr)
    cdef void correction_get_area(void *ptr, void *ptr1)
    cdef void correction_set_area(void *ptr, void *ptr1)
    cdef void correction_get_rainfall(void *ptr, void *ptr1)
    cdef void correction_set_rainfall(void *ptr, void *ptr1)
    cdef void correction_get_pet(void *ptr, void *ptr1)
    cdef void correction_set_pet(void *ptr, void *ptr1)
