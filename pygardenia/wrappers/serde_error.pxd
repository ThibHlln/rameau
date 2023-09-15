cdef class ErrorType:
    cdef void *_ptr
    cdef bint _alloc 
    @staticmethod
    cdef ErrorType _no_alloc()

cdef extern from '':
    cdef void error_type_alloc(void *ptr)
    cdef void error_type_dealloc(void *ptr)
    cdef void error_type_set_stat(void *ptr, int *val)
    cdef void error_type_get_stat(void *ptr, int *val)
    cdef void error_type_get_message(void *ptr, char *val, int *val_len)
    cdef void error_type_get_message_len(void *ptr, int *val_len)
    cdef void error_type_set_message(void *ptr, char *val, int *val_len)
