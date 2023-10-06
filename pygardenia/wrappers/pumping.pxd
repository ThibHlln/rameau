from pygardenia.wrappers._base_wrapper_class cimport BaseWrapperClass
cdef class Pumping(BaseWrapperClass):
    @staticmethod
    cdef Pumping _no_alloc()

cdef extern from '':
    cdef void pumping_alloc(void *ptr)
    cdef void pumping_dealloc(void *ptr)
    cdef void pumping_get_river(void *ptr, void *ptr1)
    cdef void pumping_set_river(void *ptr, void *ptr1)
    cdef void pumping_get_groundwater(void *ptr, void *ptr1)
    cdef void pumping_set_groundwater(void *ptr, void *ptr1)
