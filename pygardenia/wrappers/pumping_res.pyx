from pygardenia.wrappers.parameter cimport Parameter
import pygardenia as pg
from pygardenia.wrappers.utils import convert_cytopy_param

cdef class PumpingReservoir:
    def __cinit__(self, bint alloc = True, **kwargs):
        if alloc:
            pumping_res_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False
    
    def __dealloc__(self):
        if self._destroy:
            pumping_res_dealloc(&self._ptr)
    
    @property
    def coefficient(self):
        var = Parameter(alloc=False)
        pumping_res_get_coefficient(&self._ptr, &var._ptr)
        return convert_cytopy_param(var)

    @coefficient.setter
    def coefficient(self, Parameter var):
        pumping_res_set_coefficient(&self._ptr, &var._ptr)
    
    @property
    def halflife_rise(self):
        var = Parameter(alloc=False)
        pumping_res_get_halflife_rise(&self._ptr, &var._ptr)
        return convert_cytopy_param(var)

    @halflife_rise.setter
    def halflife_rise(self, Parameter var):
        pumping_res_set_halflife_rise(&self._ptr, &var._ptr)

    @property
    def halflife_fall(self):
        var = Parameter(alloc=False)
        pumping_res_get_halflife_fall(&self._ptr, &var._ptr)
        return convert_cytopy_param(var)

    @halflife_fall.setter
    def halflife_fall(self, Parameter var):
        pumping_res_set_halflife_fall(&self._ptr, &var._ptr)