from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
cdef class ForecastOptions(_BaseWrapperClass):
    @staticmethod
    cdef ForecastOptions _no_alloc()

cdef extern from '':
    cdef void forecast_options_alloc(void *ptr)
    cdef void forecast_options_dealloc(void *ptr)
    cdef void forecast_options_get_quantiles_output(void *ptr, bint *val)
    cdef void forecast_options_set_quantiles_output(void *ptr, bint *val)
    cdef void forecast_options_get_emission_date(void *ptr, void *ptr1)
    cdef void forecast_options_set_emission_date(void *ptr, void *ptr1)
    cdef void forecast_options_get_pumping_date(void *ptr, void *ptr1)
    cdef void forecast_options_set_pumping_date(void *ptr, void *ptr1)
    cdef void forecast_options_get_scope(void *ptr, int *val)
    cdef void forecast_options_set_scope(void *ptr, int *val)
    cdef void forecast_options_get_input_control(void *ptr, void *ptr1)
    cdef void forecast_options_set_input_control(void *ptr, void *ptr1)
    cdef void forecast_options_get_year_members_size(void *ptr, int *d, bint *alloc)
    cdef void forecast_options_get_year_members(void *ptr, int *val, int *d)
    cdef void forecast_options_set_year_members(void *ptr, int *val, int *d)
    cdef void forecast_options_get_quantiles_size(void *ptr, int *d, bint *alloc)
    cdef void forecast_options_get_quantiles(void *ptr, int *val, int *d)
    cdef void forecast_options_set_quantiles(void *ptr, int *val, int *d)
    cdef void forecast_options_get_correction_size(void *ptr, int* d)
    cdef void forecast_options_get_correction(void *ptr, void *ptr1, int* d)
    cdef void forecast_options_set_correction(void *ptr, void *ptr1, int* d)
    cdef void forecast_options_get_norain(void *ptr, bint *val)
    cdef void forecast_options_set_norain(void *ptr, bint *val)