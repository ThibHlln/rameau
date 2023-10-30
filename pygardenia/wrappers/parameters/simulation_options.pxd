from pygardenia.wrappers._base_wrapper_class cimport BaseWrapperClass
cdef class SimulationOptions(BaseWrapperClass):
    @staticmethod
    cdef SimulationOptions _no_alloc()

cdef extern from '':
    cdef void simulation_options_alloc(void *ptr)
    cdef void simulation_options_dealloc(void *ptr)
    cdef void simulation_options_get_starting_date(void *ptr, void *ptr1)
    cdef void simulation_options_set_starting_date(void *ptr, void *ptr1)
    cdef void simulation_options_set_default_starting_date(void *ptr)
    cdef void simulation_options_set_spinup_options(void *ptr, void *ptr1)
    cdef void simulation_options_get_spinup_options(void *ptr, void *ptr1)
    cdef void simulation_options_get_name_size(void *ptr, int * d)
    cdef void simulation_options_get_name(void *ptr, char *val, int * d)
    cdef void simulation_options_set_name(void *ptr, char *val, int * d)