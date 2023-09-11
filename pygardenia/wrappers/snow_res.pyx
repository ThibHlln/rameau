from pygardenia.wrappers.parameter cimport Parameter
from pygardenia.wrappers.degree_day cimport Degreeday
from pygardenia.wrappers.snow_correction cimport SnowCorrection
cimport pygardenia.wrappers.snow_res as wrapper
import pygardenia as pg
from pygardenia.wrappers.utils import _check_kwargs, _construct_type

cdef class SnowReservoir:
    def __cinit__(self, **kwargs):
        alloc = kwargs.get("alloc", True)
        if alloc:
            wrapper.snow_res_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False
    
    def __dealloc__(self):
        if self._destroy:
            wrapper.snow_res_dealloc(&self._ptr)

    def __init__(
            self,
            retention: dict | Parameter = None,
            melting: dict | Parameter = None,
            degreeday: dict | Degreeday = None,
            correction: dict | SnowCorrection = None,
            **kwargs
        ):

        _check_kwargs(
            kwargs,
            ["retention", "melting", "degreeday", "correction"]
        )

        if retention is not None:
            self.retention = _construct_type(retention, Parameter)
        if melting is not None:
            self.melting = _construct_type(melting, Parameter)
        if degreeday is not None:
            self.degreeday = _construct_type(degreeday, Degreeday)
        if correction is not None:
            self.correction = _construct_type(correction, SnowCorrection)
    
    @property
    def melting(self):
        var = Parameter(alloc=False)
        wrapper.snow_res_get_melting(&self._ptr, &var._ptr)
        return var

    @melting.setter
    def melting(self, Parameter var):
        wrapper.snow_res_set_melting(&self._ptr, &var._ptr)
    
    @property
    def retention(self):
        var = Parameter(alloc=False)
        wrapper.snow_res_get_retention(&self._ptr, &var._ptr)
        return var

    @retention.setter
    def retention(self, Parameter var):
        wrapper.snow_res_set_retention(&self._ptr, &var._ptr)

    @property
    def degreeday(self):
        var = Degreeday(alloc=False)
        wrapper.snow_res_get_degree_day(&self._ptr, &var._ptr)
        return var

    @degreeday.setter
    def degreeday(self, Degreeday var):
        wrapper.snow_res_set_degree_day(&self._ptr, &var._ptr)

    @property
    def correction(self):
        var = SnowCorrection(alloc=False)
        wrapper.snow_res_get_correction(&self._ptr, &var._ptr)
        return var

    @correction.setter
    def correction(self, SnowCorrection var):
        wrapper.snow_res_set_correction(&self._ptr, &var._ptr)