cdef class Model:
    cdef void *_ptr
    cdef bint _destroy 

cdef extern:
    cdef void model_alloc(void *ptr)
    cdef void model_dealloc(void *ptr)
    cdef void model_set_input_control(void *ptr, void *ptr1)
    cdef void model_get_input_control(void *ptr, void *ptr1)
    cdef void model_set_tree(void *ptr, void *ptr1)
    cdef void model_get_tree(void *ptr, void *ptr1)
    cdef void model_set_opt(void *ptr, void *ptr1)
    cdef void model_get_opt(void *ptr, void *ptr1)
    cdef void model_set_forecast(void *ptr, void *ptr1)
    cdef void model_get_forecast(void *ptr, void *ptr1)
    cdef void model_run_simulation(void *ptr, char *var, void *ptr1)
    cdef void model_run_optimization(void *ptr, char *var, void *ptr1)
    cdef void model_run_forecast(void *ptr, char *var, void *ptr1)
