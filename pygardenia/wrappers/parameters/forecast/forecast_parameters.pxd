from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
cdef class ForecastParameters(_BaseWrapperClass):
    @staticmethod
    cdef ForecastParameters _no_alloc()

cdef extern from '':
    cdef void forecast_parameters_alloc(void *ptr)
    cdef void forecast_parameters_dealloc(void *ptr)
    cdef void forecast_parameters_get_river(void *ptr, void *ptr1)
    cdef void forecast_parameters_set_river(void *ptr, void *ptr1)
    cdef void forecast_parameters_get_groundwater(void *ptr, void *ptr1)
    cdef void forecast_parameters_set_groundwater(void *ptr, void *ptr1)