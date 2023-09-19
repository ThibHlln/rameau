from pygardenia.wrappers.parameter cimport Parameter
from pygardenia.wrappers._utils import _construct_type
cimport pygardenia.wrappers.degree_day as wrapper

cdef class Degreeday:
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.degree_day_alloc(&self._ptr)
    
    def __dealloc__(self):
        if self._alloc:
            wrapper.degree_day_dealloc(&self._ptr)
    
    def __init__(self, coefficient=None, temperature=None):
        if coefficient is not None:
            self.coefficient = _construct_type(coefficient, Parameter)
        if temperature is not None:
            self.temperature = _construct_type(temperature, Parameter)

    def __eq__(self, Degreeday other):
        return (
            self.coefficient == other.coefficient and
            self.temperature == other.temperature
        )

    @staticmethod
    cdef Degreeday _no_alloc():
        cdef Degreeday wrapper = Degreeday.__new__(Degreeday, _alloc=False)
        return wrapper

    @property
    def coefficient(self):
        var = Parameter._no_alloc()
        wrapper.degree_day_get_coefficient(&self._ptr, &var._ptr)
        return var

    @coefficient.setter
    def coefficient(self, Parameter var):
        wrapper.degree_day_set_coefficient(&self._ptr, &var._ptr)
    
    @property
    def temperature(self):
        var = Parameter._no_alloc()
        wrapper.degree_day_get_temperature(&self._ptr, &var._ptr)
        return var

    @temperature.setter
    def temperature(self, Parameter var):
        wrapper.degree_day_set_temperature(&self._ptr, &var._ptr)