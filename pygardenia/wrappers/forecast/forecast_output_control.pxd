from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
cdef class ForecastOutputControl(_BaseWrapperClass):
    @staticmethod
    cdef ForecastOutputControl _no_alloc()

cdef extern from '':
    cdef void forecast_output_control_alloc(void *ptr)
    cdef void forecast_output_control_dealloc(void *ptr)
    cdef void forecast_output_control_get_dates_size(void *ptr, int *val, bint *alloc)
    cdef void forecast_output_control_get_dates(void *ptr, void *ptr1, int *val)
    cdef void forecast_output_control_get_riverflow_size(void *ptr, int *val, bint *alloc)
    cdef void forecast_output_control_get_riverflow(void *ptr, void *ptr1, int *val)
    cdef void forecast_output_control_get_watertable_size(void *ptr, int *val, bint *alloc)
    cdef void forecast_output_control_get_watertable(void *ptr, void *ptr1, int *val)