from pyavengers.wrappers.serde_error cimport ErrorType

cdef class BaseModel:
    cdef public ErrorType error
    cpdef init_model(BaseModel self, str var)
    cpdef optimize_model(BaseModel self)
    cpdef run_model(BaseModel self)
    cpdef get_opti_control(BaseModel self)

cdef extern:
    cdef void mod_main_get_error(void *ptr)
    cdef void mod_main_set_error(void *ptr)
    cdef void mod_main_init_model(char *var)
    cdef void mod_main_optimize_model()
    cdef void mod_main_run_model()
    cdef void mod_main_flush_model()
    cdef void mod_main_get_optic(void *ptr)
