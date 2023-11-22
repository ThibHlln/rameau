from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
cdef class Correction(_BaseWrapperClass):
    @staticmethod
    cdef Correction _no_alloc()

cdef extern from '':
    cdef void correction_alloc(void *ptr)
    cdef void correction_dealloc(void *ptr)
    cdef void correction_get_area(void *ptr, void *ptr1)
    cdef void correction_set_area(void *ptr, void *ptr1)
    cdef void correction_get_rainfall(void *ptr, void *ptr1)
    cdef void correction_set_rainfall(void *ptr, void *ptr1)
    cdef void correction_get_pet(void *ptr, void *ptr1)
    cdef void correction_set_pet(void *ptr, void *ptr1)
