from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
cdef class Input(_BaseWrapperClass):
    @staticmethod
    cdef Input _no_alloc()

cdef extern from '':
    cdef void input_alloc(void *ptr)
    cdef void input_dealloc(void *ptr)
    cdef void input_get_nodata(void *ptr, int *val)
    cdef void input_set_nodata(void *ptr, int *val)
    cdef void input_get_nbasin(void *ptr, int *val)
    cdef void input_set_nbasin(void *ptr, int *val)
    cdef void input_get_ntimestep(void *ptr, int *val)
    cdef void input_set_ntimestep(void *ptr, int *val)
    cdef void input_get_data_size(void *ptr, int *d, bint *alloc)
    cdef void input_get_data(void *ptr, int *d, float *val)
    cdef void input_set_data(void *ptr, int *d, float *val)
    cdef void input_get_dates_size(void *ptr, int *d, bint *alloc)
    cdef void input_get_dates(void *ptr, void *ptr1, int *d)
    cdef void input_set_dates(void *ptr, void *ptr1, int *d)
