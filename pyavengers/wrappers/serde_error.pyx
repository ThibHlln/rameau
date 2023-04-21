from libc.stdlib cimport malloc
from libc.stdlib cimport free

cdef class ErrorType:
    def __cinit__(self, bint alloc = True):
        if alloc:
            error_type_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False

    def __dealloc__(self):
        if self._destroy:
            error_type_dealloc(&self._ptr)
    
    property stat:
        def __get__(self):
            cdef int var
            error_type_get_stat(&self._ptr, &var)
            return var

        def __set__(self, int var):
            error_type_get_stat(&self._ptr, &var)
        
    property message:
        def __get__(self):
            cdef int message_len
            error_type_get_message_len(&self._ptr, &message_len)
            cdef char* message_copy = <char *> malloc((message_len + 1) * sizeof(char))
            error_type_get_message(&self._ptr, message_copy, &message_len)
            cdef bytes py_string
            py_string = message_copy
            if message_copy:
                free(message_copy)
            return py_string

        def __set__(self, char* new):
            cdef int new_len = len(new)
            error_type_set_message(&self._ptr, new, &new_len)