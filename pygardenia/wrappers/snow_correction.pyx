from pygardenia.wrappers.parameter cimport Parameter
from pygardenia.wrappers.utils import convert_cytopy_param
import pygardenia as pg

cdef class SnowCorrection:
    def __cinit__(self, bint alloc = True, **kwargs):
        if alloc:
            snow_correction_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False
    
    def __dealloc__(self):
        if self._destroy:
            snow_correction_dealloc(&self._ptr)
    
    @property
    def temperature(self):
        var = Parameter(alloc=False)
        snow_correction_get_temperature(&self._ptr, &var._ptr)
        return convert_cytopy_param(var)

    @temperature.setter
    def temperature(self, Parameter var):
        snow_correction_set_temperature(&self._ptr, &var._ptr)
    
    @property
    def rainfall(self):
        var = Parameter(alloc=False)
        snow_correction_get_rainfall(&self._ptr, &var._ptr)
        return convert_cytopy_param(var)

    @rainfall.setter
    def rainfall(self, Parameter var):
        snow_correction_set_rainfall(&self._ptr, &var._ptr)

    @property
    def pet(self):
        var = Parameter(alloc=False)
        snow_correction_get_pet(&self._ptr, &var._ptr)
        return convert_cytopy_param(var)

    @pet.setter
    def pet(self, Parameter var):
        snow_correction_set_pet(&self._ptr, &var._ptr)