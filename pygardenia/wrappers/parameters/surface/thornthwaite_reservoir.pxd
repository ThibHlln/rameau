from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
cdef class ThornthwaiteReservoir(_BaseWrapperClass):
    @staticmethod
    cdef ThornthwaiteReservoir _no_alloc()

cdef extern from '':
    cdef void thorn_res_alloc(void *ptr)
    cdef void thorn_res_dealloc(void *ptr)
    cdef void thorn_res_get_capacity(void *ptr, void *ptr1)
    cdef void thorn_res_set_capacity(void *ptr, void *ptr1)