from pygardenia.wrappers.parameter cimport Parameter
from pygardenia.wrappers.degree_day cimport Degreeday
from pygardenia.wrappers.snow_correction cimport SnowCorrection
cimport pygardenia.wrappers.snow_res as wrapper
from pygardenia.wrappers._utils import  _construct_type

cdef class SnowReservoir:
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.snow_res_alloc(&self._ptr)
    
    def __dealloc__(self):
        if self._alloc:
            wrapper.snow_res_dealloc(&self._ptr)

    def __init__(self, retention=None, melting=None, degreeday=None, correction=None):
        if retention is not None:
            self.retention = _construct_type(retention, Parameter)
        if melting is not None:
            self.melting = _construct_type(melting, Parameter)
        if degreeday is not None:
            self.degreeday = _construct_type(degreeday, Degreeday)
        if correction is not None:
            self.correction = _construct_type(correction, SnowCorrection)

    def __eq__(self, SnowReservoir other):
        return (
            self.retention == other.retention and
            self.melting == other.melting and
            self.degreeday == other.degreeday and
            self.correction == other.correction
        )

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