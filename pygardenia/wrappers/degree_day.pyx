from pygardenia.wrappers.parameter cimport Parameter
from pygardenia.wrappers.utils import _check_kwargs, _construct_type
cimport pygardenia.wrappers.degree_day as wrapper

cdef class Degreeday:
    def __cinit__(self, **kwargs):
        alloc = kwargs.get("alloc", True)
        if alloc:
            wrapper.degree_day_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False
    
    def __dealloc__(self):
        if self._destroy:
            wrapper.degree_day_dealloc(&self._ptr)
    
    def __init__(
            self,
            coefficient: dict | Parameter = None,
            temperature: dict | Parameter = None,
            **kwargs
        ):

        _check_kwargs(
            kwargs,
            ["coefficient", "temperature"]
        )

        if coefficient is not None:
            self.coefficient = _construct_type(coefficient, Parameter)
        if temperature is not None:
            self.temperature = _construct_type(temperature, Parameter)
    @property
    def coefficient(self):
        var = Parameter(alloc=False)
        wrapper.degree_day_get_coefficient(&self._ptr, &var._ptr)
        return var

    @coefficient.setter
    def coefficient(self, Parameter var):
        wrapper.degree_day_set_coefficient(&self._ptr, &var._ptr)
    
    @property
    def temperature(self):
        var = Parameter(alloc=False)
        wrapper.degree_day_get_temperature(&self._ptr, &var._ptr)
        return var

    @temperature.setter
    def temperature(self, Parameter var):
        wrapper.degree_day_set_temperature(&self._ptr, &var._ptr)