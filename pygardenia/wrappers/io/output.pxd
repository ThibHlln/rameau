from pygardenia.wrappers._base_wrapper_class cimport BaseWrapperClass
cdef class Output(BaseWrapperClass):
    @staticmethod
    cdef Output _no_alloc()

cdef extern from '':
    cdef void output_alloc(void *ptr)
    cdef void output_dealloc(void *ptr)
    cdef void output_get_data_size(void *ptr, int *d, bint *alloc)
    cdef void output_get_data(void *ptr, int* d, float *val)
    cdef void output_set_data(void *ptr, int *d, float *val)
