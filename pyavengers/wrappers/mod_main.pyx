from pyavengers.wrappers.serde_error cimport ErrorType
from pyavengers.wrappers.opti_control cimport OptiControl

cdef class BaseModel():
    def __init__(self):
        self.error = ErrorType(alloc=False)

    cpdef init_model(self, str var):
        tmp = var.encode('windows-1252')
        cdef char* outputfile = tmp
        mod_main_init_model(outputfile)
        mod_main_get_error(&self.error._ptr)

    cpdef optimize_model(self):
        mod_main_optimize_model()
        mod_main_get_error(&self.error._ptr)
        if (self.error.stat != 0):
            raise RuntimeError(self.error.message)

    cpdef run_model(self):
        mod_main_run_model()

    cpdef get_opti_control(self):
        cdef OptiControl oc
        oc = OptiControl(alloc=False)
        mod_main_get_optic(&oc._ptr)
        return oc
    
    #cpdef flush_model(self):
    #    flush_model_wrapper()