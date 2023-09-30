cdef class InputFormat:
    cdef void *_ptr
    cdef bint _alloc 
    @staticmethod
    cdef InputFormat _no_alloc()

cdef extern from '':
    cdef void input_format_alloc(void *ptr)
    cdef void input_format_dealloc(void *ptr)
    cdef void input_format_get_meteo_files(void *ptr, bint *val)
    cdef void input_format_set_meteo_files(void *ptr, bint *val)
    cdef void input_format_get_starting_date(void *ptr, void *ptr2)
    cdef void input_format_set_starting_date(void *ptr, void *ptr2)
    cdef void input_format_get_tstep(void *ptr, int *val)
    cdef void input_format_set_tstep(void *ptr, int *val)