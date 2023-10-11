from pygardenia.wrappers._base_wrapper_class cimport BaseWrapperClass
from pygardenia.wrappers.io.input_control cimport InputControl
cdef class ForecastOptions(BaseWrapperClass):
    cdef public InputControl input_control
    @staticmethod
    cdef ForecastOptions _no_alloc()

cdef extern from '':
    cdef void forecast_options_alloc(void *ptr)
    cdef void forecast_options_dealloc(void *ptr)
    cdef void forecast_options_get_emission_date(void *ptr, void *ptr1)
    cdef void forecast_options_set_emission_date(void *ptr, void *ptr1)
    cdef void forecast_options_set_default_emission_date(void *ptr)
    cdef void forecast_options_get_scope(void *ptr, int *val)
    cdef void forecast_options_set_scope(void *ptr, int *val)
    cdef void forecast_options_get_files(void *ptr, void *ptr1)
    cdef void forecast_options_set_files(void *ptr, void *ptr1)
    cdef void forecast_options_get_input_format(void *ptr, void *ptr1)
    cdef void forecast_options_set_input_format(void *ptr, void *ptr1)
    cdef void forecast_options_get_year_members_size(void *ptr, int *d, bint *alloc)
    cdef void forecast_options_get_year_members(void *ptr, int *val, int *d)
    cdef void forecast_options_set_year_members(void *ptr, int *val, int *d)
    cdef void forecast_options_get_correction_size(void *ptr, int* d)
    cdef void forecast_options_get_correction(void *ptr, void *ptr1, int* d)
    cdef void forecast_options_set_correction(void *ptr, void *ptr1, int* d)