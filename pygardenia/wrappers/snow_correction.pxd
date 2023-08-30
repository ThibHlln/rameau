cdef class SnowCorrection:
    cdef void *_ptr
    cdef bint _destroy 

cdef extern:
    cdef void snow_correction_alloc(void *ptr)
    cdef void snow_correction_dealloc(void *ptr)
    cdef void snow_correction_get_temperature(void *ptr, void *ptr1)
    cdef void snow_correction_set_temperature(void *ptr, void *ptr1)
    cdef void snow_correction_get_rainfall(void *ptr, void *ptr1)
    cdef void snow_correction_set_rainfall(void *ptr, void *ptr1)
    cdef void snow_correction_get_pet(void *ptr, void *ptr1)
    cdef void snow_correction_set_pet(void *ptr, void *ptr1)
