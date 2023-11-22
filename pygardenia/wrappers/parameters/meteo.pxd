from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
cdef class Meteo(_BaseWrapperClass):
    @staticmethod
    cdef Meteo _no_alloc()

cdef extern from '':
    cdef void meteo_alloc(void *ptr)
    cdef void meteo_dealloc(void *ptr)
    cdef void meteo_get_zones_size(void *ptr, int *d, bint *alloc)
    cdef void meteo_get_zones(void *ptr, int *val, int *d)
    cdef void meteo_set_zones(void *ptr, int *val, int *d)
    cdef void meteo_get_weights_size(void *ptr, int *d, bint *alloc)
    cdef void meteo_get_weights(void *ptr, float *val, int *d)
    cdef void meteo_set_weights(void *ptr, float *val, int *d)
