cdef class TransferReservoir:
    cdef void *_ptr
    cdef bint _destroy 

cdef extern:
    cdef void transfer_alloc(void *ptr)
    cdef void transfer_dealloc(void *ptr)
    cdef void transfer_get_halflife(void *ptr, void *ptr1)
    cdef void transfer_set_halflife(void *ptr, void *ptr1)
    cdef void transfer_get_runsee(void *ptr, void *ptr1)
    cdef void transfer_set_runsee(void *ptr, void *ptr1)
    cdef void transfer_get_overflow(void *ptr, void *ptr1)
    cdef void transfer_set_overflow(void *ptr, void *ptr1)