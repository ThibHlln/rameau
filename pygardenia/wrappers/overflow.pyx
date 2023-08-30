from pygardenia.wrappers.parameter cimport Parameter
from pygardenia.wrappers.utils import convert_cytopy_param
import pygardenia as pg

cdef class Overflow:
    def __cinit__(self, bint alloc = True, **kwargs):
        if alloc:
            overflow_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False
    
    def __dealloc__(self):
        if self._destroy:
            overflow_dealloc(&self._ptr)

    @property
    def threshold(self):
        var = Parameter(alloc=False)
        overflow_get_threshold(&self._ptr, &var._ptr)
        return convert_cytopy_param(var)

    @threshold.setter
    def threshold(self, Parameter var):
        overflow_set_threshold(&self._ptr, &var._ptr)
    
    @property
    def halflife(self):
        var = Parameter(alloc=False)
        overflow_get_halflife(&self._ptr, &var._ptr)
        return convert_cytopy_param(var)

    @halflife.setter
    def halflife(self, Parameter var):
        overflow_set_halflife(&self._ptr, &var._ptr)
    
    @property
    def loss(self):
        cdef char var[20+1]
        overflow_get_loss(&self._ptr, var)
        return var.decode('utf-8')

    @loss.setter
    def loss(self, char* var):
        overflow_set_loss(&self._ptr, var)
