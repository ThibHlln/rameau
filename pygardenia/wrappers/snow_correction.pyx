from pygardenia.wrappers.parameter cimport Parameter
from pygardenia.wrappers._utils import _construct_type
cimport pygardenia.wrappers.snow_correction as wrapper

cdef class SnowCorrection:
    def __cinit__(self,  *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.snow_correction_alloc(&self._ptr)
    
    def __dealloc__(self):
        if self._alloc:
            wrapper.snow_correction_dealloc(&self._ptr)
    
    def __init__(self, rainfall=None, pet=None, temperature=None):
        if rainfall is not None:
            self.rainfall = _construct_type(rainfall, Parameter)
        if temperature is not None:
            self.temperature = _construct_type(temperature, Parameter)
        if pet is not None:
            self.pet = _construct_type(pet, Parameter)

    def __eq__(self, SnowCorrection other):
        return (
            self.rainfall == other.rainfall and
            self.temperature == other.temperature and
            self.pet == other.pet
        )

    @staticmethod
    cdef SnowCorrection _no_alloc():
        cdef SnowCorrection wrapper = SnowCorrection.__new__(SnowCorrection, _alloc=False)
        return wrapper

    @property
    def temperature(self):
        var = Parameter._no_alloc()
        wrapper.snow_correction_get_temperature(&self._ptr, &var._ptr)
        return var

    @temperature.setter
    def temperature(self, Parameter var):
        wrapper.snow_correction_set_temperature(&self._ptr, &var._ptr)
    
    @property
    def rainfall(self):
        var = Parameter._no_alloc()
        wrapper.snow_correction_get_rainfall(&self._ptr, &var._ptr)
        return var

    @rainfall.setter
    def rainfall(self, Parameter var):
        wrapper.snow_correction_set_rainfall(&self._ptr, &var._ptr)

    @property
    def pet(self):
        var = Parameter._no_alloc()
        wrapper.snow_correction_get_pet(&self._ptr, &var._ptr)
        return var

    @pet.setter
    def pet(self, Parameter var):
        wrapper.snow_correction_set_pet(&self._ptr, &var._ptr)