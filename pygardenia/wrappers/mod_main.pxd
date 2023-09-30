cdef extern from '':
    cdef void mod_main_get_error(void *ptr)
    cdef void mod_main_set_error(void *ptr)