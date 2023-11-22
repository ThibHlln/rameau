from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
cdef class SnowCorrection(_BaseWrapperClass):
    @staticmethod
    cdef SnowCorrection _no_alloc()

cdef extern from '':
    cdef void snow_correction_alloc(void *ptr)
    cdef void snow_correction_dealloc(void *ptr)
    cdef void snow_correction_get_temperature(void *ptr, void *ptr1)
    cdef void snow_correction_set_temperature(void *ptr, void *ptr1)
    cdef void snow_correction_get_rainfall(void *ptr, void *ptr1)
    cdef void snow_correction_set_rainfall(void *ptr, void *ptr1)
    cdef void snow_correction_get_pet(void *ptr, void *ptr1)
    cdef void snow_correction_set_pet(void *ptr, void *ptr1)
