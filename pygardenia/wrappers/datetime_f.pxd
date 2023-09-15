cdef class Datetime_f:
    cdef void *_ptr
    cdef bint _alloc
    @staticmethod
    cdef Datetime_f _no_alloc()

cdef extern from '':
    cdef void datetime_alloc(void *ptr)
    cdef void datetime_dealloc(void *ptr)
    cdef void datetime_get_datetime(void *ptr, int *year,
        int *month, int *day, int *hour,
        int *minute, int *second, int *millisecond
    )
    cdef void datetime_set_datetime(void *ptr, int *year,
        int *month, int *day, int *hour,
        int *minute, int *second, int *millisecond
    )