from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
cdef class StatesControl(_BaseWrapperClass):
    @staticmethod
    cdef StatesControl _no_alloc()

cdef extern from '':
    cdef void states_control_alloc(void *ptr)
    cdef void states_control_dealloc(void *ptr)
    cdef void states_control_get_states_size(void *ptr, int *d, bint *alloc)
    cdef void states_control_get_states(void *ptr, void * ptr1, int *d)
    cdef void states_control_set_states(void *ptr, void * ptr1, int *d)
    cdef void states_control_sub_config_states_from_file(void * ptr, char *var, int *len1)