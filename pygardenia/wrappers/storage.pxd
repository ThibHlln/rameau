cdef class Storage:
    cdef void *_ptr
    cdef bint _destroy 

cdef extern:
    cdef void storage_alloc(void *ptr)
    cdef void storage_dealloc(void *ptr)
    cdef void storage_get_coefficient(void *ptr, void *ptr1)
    cdef void storage_set_coefficient(void *ptr, void *ptr1)
    cdef void storage_get_regression(void *ptr, bint *val)
    cdef void storage_set_regression(void *ptr, bint *val)
