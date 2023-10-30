from pygardenia.wrappers._base_wrapper_class cimport BaseWrapperClass
cdef class SpinupOptions(BaseWrapperClass):
    @staticmethod
    cdef SpinupOptions _no_alloc()

cdef extern from '':
    cdef void spinup_options_alloc(void *ptr)
    cdef void spinup_options_dealloc(void *ptr)
    cdef void spinup_options_get_starting_date(void *ptr, void *ptr1)
    cdef void spinup_options_set_starting_date(void *ptr, void *ptr1)
    cdef void spinup_options_set_default_starting_date(void *ptr)
    cdef void spinup_options_get_ending_date(void *ptr, void *ptr1)
    cdef void spinup_options_set_ending_date(void *ptr, void *ptr1)
    cdef void spinup_options_set_default_ending_date(void *ptr)
    cdef void spinup_options_get_cycles(void *ptr, int *val)
    cdef void spinup_options_set_cycles(void *ptr, int *val)