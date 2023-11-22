from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
cdef class River(_BaseWrapperClass):
    @staticmethod
    cdef River _no_alloc()

cdef extern from '':
    cdef void river_alloc(void *ptr)
    cdef void river_dealloc(void *ptr)
    cdef void river_get_area(void *ptr, void *ptr1)
    cdef void river_set_area(void *ptr, void *ptr1)
    cdef void river_get_minimum_riverflow(void *ptr, void *ptr1)
    cdef void river_set_minimum_riverflow(void *ptr, void *ptr1)
    cdef void river_get_concentration(void *ptr, void *ptr1)
    cdef void river_set_concentration(void *ptr, void *ptr1)
    cdef void river_get_propagation(void *ptr, void *ptr1)
    cdef void river_set_propagation(void *ptr, void *ptr1)
    cdef void river_get_weight(void *ptr, float *val)
    cdef void river_set_weight(void *ptr, float *val)
    cdef void river_get_obslim(void *ptr, float *val)
    cdef void river_set_obslim(void *ptr, float *val)
