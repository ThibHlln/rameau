from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
cdef class ForecastCorrection(_BaseWrapperClass):
    @staticmethod
    cdef ForecastCorrection _no_alloc()

cdef extern from '':
    cdef void forecast_correction_alloc(void *ptr)
    cdef void forecast_correction_dealloc(void *ptr)
    cdef void forecast_correction_get_halflife(void *ptr, float *val)
    cdef void forecast_correction_set_halflife(void *ptr, float *val)