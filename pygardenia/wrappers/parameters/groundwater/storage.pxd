from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
cdef class Storage(_BaseWrapperClass):
    @staticmethod
    cdef Storage _no_alloc()

cdef extern from '':
    cdef void storage_alloc(void *ptr)
    cdef void storage_dealloc(void *ptr)
    cdef void storage_get_coefficient(void *ptr, void *ptr1)
    cdef void storage_set_coefficient(void *ptr, void *ptr1)
    cdef void storage_get_regression(void *ptr, bint *val)
    cdef void storage_set_regression(void *ptr, bint *val)
