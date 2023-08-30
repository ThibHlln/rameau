from pygardenia.wrappers.parameter cimport Parameter
from pygardenia.wrappers.degree_day cimport Degreeday
from pygardenia.wrappers.snow_correction cimport SnowCorrection
import pygardenia as pg
from pygardenia.wrappers.utils import (
    convert_cytopy_param,
    convert_cytopy_degree_day,
    convert_cytopy_snow_correction
)

cdef class SnowReservoir:
    def __cinit__(self, bint alloc = True, **kwargs):
        if alloc:
            snow_res_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False
    
    def __dealloc__(self):
        if self._destroy:
            snow_res_dealloc(&self._ptr)
    
    @property
    def melting(self):
        var = Parameter(alloc=False)
        snow_res_get_melting(&self._ptr, &var._ptr)
        return convert_cytopy_param(var)

    @melting.setter
    def melting(self, Parameter var):
        snow_res_set_melting(&self._ptr, &var._ptr)
    
    @property
    def retention(self):
        var = Parameter(alloc=False)
        snow_res_get_retention(&self._ptr, &var._ptr)
        return convert_cytopy_param(var)

    @retention.setter
    def retention(self, Parameter var):
        snow_res_set_retention(&self._ptr, &var._ptr)

    @property
    def degreeday(self):
        var = Degreeday(alloc=False)
        snow_res_get_degree_day(&self._ptr, &var._ptr)
        return convert_cytopy_degree_day(var)

    @degreeday.setter
    def degreeday(self, Degreeday var):
        snow_res_set_degree_day(&self._ptr, &var._ptr)

    @property
    def correction(self):
        var = SnowCorrection(alloc=False)
        snow_res_get_correction(&self._ptr, &var._ptr)
        return convert_cytopy_snow_correction(var)

    @correction.setter
    def correction(self, SnowCorrection var):
        snow_res_set_correction(&self._ptr, &var._ptr)