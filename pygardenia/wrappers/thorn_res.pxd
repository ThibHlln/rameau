cdef class ThornthwaiteReservoir:
    cdef void *_ptr
    cdef bint _alloc 
    @staticmethod
    cdef ThornthwaiteReservoir _no_alloc()

cdef extern from '':
    cdef void thorn_res_alloc(void *ptr)
    cdef void thorn_res_dealloc(void *ptr)
    cdef void thorn_res_get_capacity(void *ptr, void *ptr1)
    cdef void thorn_res_set_capacity(void *ptr, void *ptr1)