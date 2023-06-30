cdef class Output:
    cdef void *_ptr
    cdef bint _destroy 

cdef extern:
    cdef void output_alloc(void *ptr)
    cdef void output_dealloc(void *ptr)
    cdef void output_get_data_size(void *ptr, int *val, bint *alloc)
    cdef void output_get_data(void *ptr, void *ptr1, float *val)
