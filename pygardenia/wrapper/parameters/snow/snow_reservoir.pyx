from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
from pygardenia.wrappers.parameters.parameter cimport Parameter
from pygardenia.wrappers.parameters.snow.degree_day cimport Degreeday
from pygardenia.wrappers.parameters.snow.snow_correction cimport SnowCorrection
cimport pygardenia.wrappers.parameters.snow.snow_reservoir as wrapper
from pygardenia.wrappers._utils import  _build_type

cdef class SnowReservoir(_BaseWrapperClass):
    __slots__ = (
        "retention", "melting", "degreeday", "correction"
    )
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.snow_res_alloc(&self._ptr)
    
    def __dealloc__(self):
        if self._alloc:
            wrapper.snow_res_dealloc(&self._ptr)

    def __init__(self, retention=None, melting=None, degreeday=None, correction=None):
        if retention is not None:
            self.retention = _build_type(retention, Parameter)
        if melting is not None:
            self.melting = _build_type(melting, Parameter)
        if degreeday is not None:
            self.degreeday = _build_type(degreeday, Degreeday)
        if correction is not None:
            self.correction = _build_type(correction, SnowCorrection)

    @staticmethod
    cdef SnowReservoir _no_alloc():
        cdef SnowReservoir wrapper = SnowReservoir.__new__(SnowReservoir, _alloc=False)
        return wrapper
    
    @property
    def melting(self):
        var = Parameter._no_alloc()
        wrapper.snow_res_get_melting(&self._ptr, &var._ptr)
        return var

    @melting.setter
    def melting(self, Parameter var):
        wrapper.snow_res_set_melting(&self._ptr, &var._ptr)
    
    @property
    def retention(self):
        var = Parameter._no_alloc()
        wrapper.snow_res_get_retention(&self._ptr, &var._ptr)
        return var

    @retention.setter
    def retention(self, Parameter var):
        wrapper.snow_res_set_retention(&self._ptr, &var._ptr)

    @property
    def degreeday(self):
        var = Degreeday._no_alloc()
        wrapper.snow_res_get_degree_day(&self._ptr, &var._ptr)
        return var

    @degreeday.setter
    def degreeday(self, Degreeday var):
        wrapper.snow_res_set_degree_day(&self._ptr, &var._ptr)

    @property
    def correction(self):
        var = SnowCorrection._no_alloc()
        wrapper.snow_res_get_correction(&self._ptr, &var._ptr)
        return var

    @correction.setter
    def correction(self, SnowCorrection var):
        wrapper.snow_res_set_correction(&self._ptr, &var._ptr)