#from pygardenia.wrappers.serde_error cimport ErrorType
#from pygardenia.wrappers.output_control cimport OutputControl

#cpdef update_to_toml(str var1, str var2):
#    error = ErrorType(_alloc=False)
#    tmp1 = var1.encode('utf-8')
#    tmp2 = var2.encode('utf-8')
#    cdef char* old_file = tmp1
#    cdef char* new_file = tmp2
#    mod_main_update_toml(old_file, new_file)
#    mod_main_get_error(&error._ptr)
#    if error.stat != 0:
#        raise RuntimeError(error.message)
#
#cdef class BaseModel():
#    def __init__(self):
#        self.error = ErrorType(_alloc=False)
#
#    cpdef load_model_from_toml(self, str var):
#        tmp = var.encode('utf-8')
#        cdef char* file_toml = tmp
#        mod_main_load_model_from_toml(file_toml)
#        mod_main_get_error(&self.error._ptr)
#    
#    cpdef init_model(self):
#        mod_main_init_model()
#        mod_main_get_error(&self.error._ptr)
#        if self.error.stat != 0:
#            raise RuntimeError(self.error.message)
#
#    cpdef reset_model(self):
#        mod_main_reset_model()
#
#    cpdef run_model(self):
#        mod_main_run_model()
#        mod_main_get_error(&self.error._ptr)
#        if self.error.stat != 0:
#            raise RuntimeError(self.error.message)
#
#    cpdef optimize_model(self):
#        mod_main_optimize_model()
#        mod_main_get_error(&self.error._ptr)
#        if self.error.stat != 0:
#            raise RuntimeError(self.error.message)
#
#    cpdef forecast_model(self):
#        mod_main_forecast_model()
#        mod_main_get_error(&self.error._ptr)
#        if self.error.stat != 0:
#            raise RuntimeError(self.error.message)
#    
#    cpdef get_outputs(self):
#        cdef void *ptr
#        mod_main_get_outputc(&ptr)
#        mod_main_get_error(&self.error._ptr)
#        if self.error.stat != 0:
#            raise RuntimeError(self.error.message)
#        oc = OutputControl(_alloc=False)
#        oc._ptr = ptr
#        return oc
#
#    cpdef get_outputs_forecast(self):
#        cdef void *ptr
#        forecast_control_get_outputcf(&ptr)
#        mod_main_get_error(&self.error._ptr)
#        if self.error.stat != 0:
#            raise RuntimeError(self.error.message)
#        oc = OutputControl(_alloc=False)
#        oc._ptr = ptr
#        return oc