cdef class Overflow:
    cdef void *_ptr
    cdef bint _alloc
    @staticmethod
    cdef Overflow _no_alloc()

cdef extern from '':
    cdef void overflow_alloc(void *ptr)
    cdef void overflow_dealloc(void *ptr)
    cdef void overflow_get_threshold(void *ptr, void *ptr1)
    cdef void overflow_set_threshold(void *ptr, void *ptr1)
    cdef void overflow_get_halflife(void *ptr, void *ptr1)
    cdef void overflow_set_halflife(void *ptr, void *ptr1)
    cdef void overflow_get_loss(void *ptr, char *val)
    cdef void overflow_set_loss(void *ptr, char *val)
