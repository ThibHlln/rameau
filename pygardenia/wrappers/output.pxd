cdef class Output:
    cdef void *_ptr
    cdef bint _alloc
    @staticmethod
    cdef Output _no_alloc()

cdef extern from '':
    cdef void output_alloc(void *ptr)
    cdef void output_dealloc(void *ptr)
    cdef void output_get_data_size(void *ptr, int *d, bint *alloc)
    cdef void output_get_data(void *ptr, int* d, float *val)
