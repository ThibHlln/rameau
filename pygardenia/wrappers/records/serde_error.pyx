from libc.stdlib cimport malloc
from libc.stdlib cimport free
cimport pygardenia.wrappers.records.serde_error as wrapper

cdef class ErrorType:
    def __cinit__(self, *args, **kwargs):
        if self._alloc:
            wrapper.error_type_alloc(&self._ptr)

    def __dealloc__(self):
        if self._alloc:
            wrapper.error_type_dealloc(&self._ptr)
    
    @staticmethod
    cdef ErrorType _no_alloc():
        cdef ErrorType wrapper = ErrorType.__new__(ErrorType, _alloc=False)
        return wrapper

    @property
    def stat(self):
        cdef int var
        wrapper.error_type_get_stat(&self._ptr, &var)
        return var
    
    @stat.setter
    def stat(self, int var):
        wrapper.error_type_set_stat(&self._ptr, &var)
        
    @property
    def message(self):
        cdef int message_len
        wrapper.error_type_get_message_len(&self._ptr, &message_len)
        cdef char* message_copy = <char *> malloc((message_len + 1) * sizeof(char))
        wrapper.error_type_get_message(&self._ptr, message_copy, &message_len)
        cdef bytes py_string
        py_string = message_copy
        if message_copy:
            free(message_copy)
        return py_string