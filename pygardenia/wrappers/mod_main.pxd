#from pygardenia.wrappers.serde_error cimport ErrorType

#cpdef update_to_toml(str var1, str var2)

#cdef class BaseModel:
#    cdef public ErrorType error
#    cpdef load_model_from_toml(BaseModel self, str var)
#    cpdef reset_model(BaseModel self)
#    cpdef init_model(BaseModel self)
#    cpdef run_model(BaseModel self)
#    cpdef optimize_model(BaseModel self)
#    cpdef forecast_model(BaseModel self)
#    cpdef get_outputs(BaseModel self)
#    cpdef get_outputs_forecast(BaseModel self)

cdef extern from '':
    cdef void mod_main_get_error(void *ptr)
    cdef void mod_main_set_error(void *ptr)
    #cdef void mod_main_get_outputc(void *ptr)
    #cdef void forecast_control_get_outputcf(void *ptr)
    #cdef void mod_main_load_model_from_toml(char *var)
    #cdef void mod_main_update_toml(char *var1, char *var2)
    #cdef void mod_main_init_model()
    #cdef void mod_main_reset_model()
    #cdef void mod_main_run_model()
    #cdef void mod_main_optimize_model()
    #cdef void mod_main_forecast_model()
    #cdef void mod_main_write_model_outputs()
    #cdef void mod_main_write_forecast_outputs()
