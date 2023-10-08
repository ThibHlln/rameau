from pygardenia.wrappers._base_wrapper_class cimport BaseWrapperClass
from pygardenia.wrappers.io.input_control cimport InputControl
cdef class Forecast(BaseWrapperClass):
    cdef public InputControl input_control
    @staticmethod
    cdef Forecast _no_alloc()

cdef extern from '':
    cdef void forecast_alloc(void *ptr)
    cdef void forecast_dealloc(void *ptr)
    cdef void forecast_get_emission_date(void *ptr, void *ptr1)
    cdef void forecast_set_emission_date(void *ptr, void *ptr1)
    cdef void forecast_set_default_emission_date(void *ptr)
    cdef void forecast_get_scope(void *ptr, int *val)
    cdef void forecast_set_scope(void *ptr, int *val)
    cdef void forecast_get_files(void *ptr, void *ptr1)
    cdef void forecast_set_files(void *ptr, void *ptr1)
    cdef void forecast_get_input_format(void *ptr, void *ptr1)
    cdef void forecast_set_input_format(void *ptr, void *ptr1)
    cdef void forecast_get_year_members_size(void *ptr, int *d, bint *alloc)
    cdef void forecast_get_year_members(void *ptr, int *val, int *d)
    cdef void forecast_set_year_members(void *ptr, int *val, int *d)