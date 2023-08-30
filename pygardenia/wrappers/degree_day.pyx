from pygardenia.wrappers.parameter cimport Parameter
from pygardenia.wrappers.utils import convert_cytopy_param
import pygardenia as pg

cdef class Degreeday:
    def __cinit__(self, bint alloc = True, **kwargs):
        if alloc:
            degree_day_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False
    
    def __dealloc__(self):
        if self._destroy:
            degree_day_dealloc(&self._ptr)
    
    @property
    def coefficient(self):
        var = Parameter(alloc=False)
        degree_day_get_coefficient(&self._ptr, &var._ptr)
        return convert_cytopy_param(var)

    @coefficient.setter
    def coefficient(self, Parameter var):
        degree_day_set_coefficient(&self._ptr, &var._ptr)
    
    @property
    def temperature(self):
        var = Parameter(alloc=False)
        degree_day_get_temperature(&self._ptr, &var._ptr)
        return convert_cytopy_param(var)

    @temperature.setter
    def temperature(self, Parameter var):
        degree_day_set_temperature(&self._ptr, &var._ptr)