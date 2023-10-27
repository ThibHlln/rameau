from pygardenia.wrappers._base_wrapper_class cimport BaseWrapperClass
cdef class Model(BaseWrapperClass):
    @staticmethod
    cdef Model _no_alloc()

cdef extern from '':
    cdef void model_alloc(void *ptr)
    cdef void model_dealloc(void *ptr)
    cdef void model_set_input_control(void *ptr, void *ptr1)
    cdef void model_get_input_control(void *ptr, void *ptr1)
    cdef void model_get_init_states(void *ptr, void *ptr1)
    cdef void model_set_init_states(void *ptr, void *ptr1)
    cdef void model_get_starting_date(void *ptr, void *ptr1)
    cdef void model_set_starting_date(void *ptr, void *ptr1)
    cdef void model_set_default_starting_date(void *ptr)
    cdef void model_set_tree(void *ptr, void *ptr1)
    cdef void model_get_tree(void *ptr, void *ptr1)
    cdef void model_set_opt(void *ptr, void *ptr1)
    cdef void model_get_opt(void *ptr, void *ptr1)
    cdef void model_set_forecast_options(void *ptr, void *ptr1)
    cdef void model_get_forecast_options(void *ptr, void *ptr1)
    cdef void model_run_simulation(void *ptr, char *var, void *ptr1)
    cdef void model_run_optimization(void *ptr, char *var, void *ptr1, void *ptr2)
    cdef void model_run_forecast(void *ptr, char *var, void *ptr1, void *ptr2)
    cdef void model_dump_to_toml(void *ptr, char *file_toml, char *name, void *ptr1, int *len1)
    cdef void model_load_from_toml(void *ptr, char *file_toml, int *len1)
    cdef void model_set_inputc_forecast(void *ptr, void *ptr1)
    cdef void model_set_default_inputc_forecast(void *ptr)
    cdef void model_set_default_init_states(void *ptr)
