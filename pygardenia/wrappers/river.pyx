from pygardenia.wrappers.parameter cimport Parameter
from pygardenia.wrappers.utils import convert_cytopy_param
import pygardenia as pg

cdef class River:
    def __cinit__(self, bint alloc = True, **kwargs):
        if alloc:
            river_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False
    
    def __dealloc__(self):
        if self._destroy:
            river_dealloc(&self._ptr)

    @property
    def weight(self):
        cdef float val
        river_get_weight(&self._ptr, &val)
        return val
        
    @weight.setter
    def weight(self, float val):
        river_set_weight(&self._ptr,  &val)
    
    @property
    def area(self):
        var = Parameter(alloc=False)
        river_get_area(&self._ptr, &var._ptr)
        return convert_cytopy_param(var)

    @area.setter
    def area(self, Parameter var):
        river_set_area(&self._ptr, &var._ptr)
    
    @property
    def minimum_riverflow(self):
        var = Parameter(alloc=False)
        river_get_minimum_riverflow(&self._ptr, &var._ptr)
        return convert_cytopy_param(var)

    @minimum_riverflow.setter
    def minimum_riverflow(self, Parameter var):
        river_set_minimum_riverflow(&self._ptr, &var._ptr)
    
    @property
    def concentration(self):
        var = Parameter(alloc=False)
        river_get_concentration(&self._ptr, &var._ptr)
        return convert_cytopy_param(var)

    @concentration.setter
    def concentration(self, Parameter var):
        river_set_concentration(&self._ptr, &var._ptr)

    @property
    def propagation(self):
        var = Parameter(alloc=False)
        river_get_propagation(&self._ptr, &var._ptr)
        return convert_cytopy_param(var)

    @propagation.setter
    def propagation(self, Parameter var):
        river_set_propagation(&self._ptr, &var._ptr)