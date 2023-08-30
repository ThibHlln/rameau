from pygardenia.wrappers.parameter cimport Parameter
import pygardenia as pg
from pygardenia.wrappers.utils import convert_cytopy_param

cdef class ThornthwaiteReservoir:
    def __cinit__(self, bint alloc = True, **kwargs):
        if alloc:
            thorn_res_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False
    
    def __dealloc__(self):
        if self._destroy:
            thorn_res_dealloc(&self._ptr)
    
    @property
    def capacity(self):
        var = Parameter(alloc=False)
        thorn_res_get_capacity(&self._ptr, &var._ptr)
        return convert_cytopy_param(var)

    @capacity.setter
    def capacity(self, Parameter var):
        thorn_res_set_capacity(&self._ptr, &var._ptr)
    