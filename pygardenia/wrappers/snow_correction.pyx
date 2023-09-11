from pygardenia.wrappers.parameter cimport Parameter
from pygardenia.wrappers.utils import _check_kwargs, _construct_type
cimport pygardenia.wrappers.snow_correction as wrapper

cdef class SnowCorrection:
    def __cinit__(self, **kwargs):
        alloc = kwargs.get("alloc", True)
        if alloc:
            wrapper.snow_correction_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False
    
    def __dealloc__(self):
        if self._destroy:
            wrapper.snow_correction_dealloc(&self._ptr)
    
    def __init__(
            self,
            rainfall: dict | Parameter = None,
            pet: dict | Parameter = None,
            temperature: dict | Parameter = None,
            **kwargs
        ):

        _check_kwargs(
            kwargs,
            ["rainfall", "pet", "temperature"]
        )

        if rainfall is not None:
            self.rainfall = _construct_type(rainfall, Parameter)
        if temperature is not None:
            self.temperature = _construct_type(temperature, Parameter)
        if pet is not None:
            self.pet = _construct_type(pet, Parameter)

    @property
    def temperature(self):
        var = Parameter(alloc=False)
        wrapper.snow_correction_get_temperature(&self._ptr, &var._ptr)
        return var

    @temperature.setter
    def temperature(self, Parameter var):
        wrapper.snow_correction_set_temperature(&self._ptr, &var._ptr)
    
    @property
    def rainfall(self):
        var = Parameter(alloc=False)
        wrapper.snow_correction_get_rainfall(&self._ptr, &var._ptr)
        return var

    @rainfall.setter
    def rainfall(self, Parameter var):
        wrapper.snow_correction_set_rainfall(&self._ptr, &var._ptr)

    @property
    def pet(self):
        var = Parameter(alloc=False)
        wrapper.snow_correction_get_pet(&self._ptr, &var._ptr)
        return var

    @pet.setter
    def pet(self, Parameter var):
        wrapper.snow_correction_set_pet(&self._ptr, &var._ptr)