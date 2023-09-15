cdef class Degreeday:
    cdef void *_ptr
    cdef bint _alloc
    @staticmethod
    cdef Degreeday _no_alloc()

cdef extern from '':
    cdef void degree_day_alloc(void *ptr)
    cdef void degree_day_dealloc(void *ptr)
    cdef void degree_day_get_coefficient(void *ptr, void *ptr1)
    cdef void degree_day_set_coefficient(void *ptr, void *ptr1)
    cdef void degree_day_get_temperature(void *ptr, void *ptr1)
    cdef void degree_day_set_temperature(void *ptr, void *ptr1)
