cdef class ProgressiveReservoir:
    cdef void *_ptr
    cdef bint _destroy 

cdef extern:
    cdef void edijatno_alloc(void *ptr)
    cdef void edijatno_dealloc(void *ptr)
    cdef void edijatno_get_capacity(void *ptr, void *ptr1)
    cdef void edijatno_set_capacity(void *ptr, void *ptr1)
    cdef void edijatno_get_pet_decrease(void *ptr, bint *var)
    cdef void edijatno_set_pet_decrease(void *ptr, bint *var)