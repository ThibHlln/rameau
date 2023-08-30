from pygardenia.wrappers.parameter cimport Parameter
from pygardenia.wrappers.utils import convert_cytopy_param
import pygardenia as pg

cdef class Storage:
    def __cinit__(self, bint alloc = True, **kwargs):
        if alloc:
            storage_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False
    
    def __dealloc__(self):
        if self._destroy:
            storage_dealloc(&self._ptr)

    @property
    def regression(self):
        cdef bint val
        storage_get_regression(&self._ptr, &val)
        return val
        
    @regression.setter
    def regression(self, bint val):
        storage_set_regression(&self._ptr,  &val)
    
    @property
    def coefficient(self):
        var = Parameter(alloc=False)
        storage_get_coefficient(&self._ptr, &var._ptr)
        return convert_cytopy_param(var)

    @coefficient.setter
    def coefficient(self, Parameter var):
        storage_set_coefficient(&self._ptr, &var._ptr)
    