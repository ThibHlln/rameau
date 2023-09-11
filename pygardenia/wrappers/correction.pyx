from pygardenia.wrappers.parameter cimport Parameter
cimport pygardenia.wrappers.correction as wrapper
from pygardenia.wrappers.utils import _check_kwargs, _construct_type

cdef class Correction:
    def __cinit__(self, **kwargs):
        alloc = kwargs.get("alloc", True)
        if alloc:
            wrapper.correction_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False
    
    def __dealloc__(self):
        if self._destroy:
            wrapper.correction_dealloc(&self._ptr)

    def __init__(
            self,
            area: dict | Parameter = None,
            rainfall: dict | Parameter = None,
            pet: dict | Parameter = None,
            **kwargs
        ):

        _check_kwargs(
            kwargs,
            ["area", "rainfall", "pet"]
        )

        if area is not None:
            self.area = _construct_type(area, Parameter)
        if rainfall is not None:
            self.rainfall = _construct_type(rainfall, Parameter)
        if pet is not None:
            self.pet = _construct_type(pet, Parameter)
    
    @property
    def area(self):
        var = Parameter(alloc=False)
        wrapper.correction_get_area(&self._ptr, &var._ptr)
        return var

    @area.setter
    def area(self, Parameter var):
        wrapper.correction_set_area(&self._ptr, &var._ptr)
    
    @property
    def rainfall(self):
        var = Parameter(alloc=False)
        wrapper.correction_get_rainfall(&self._ptr, &var._ptr)
        return var

    @rainfall.setter
    def rainfall(self, Parameter var):
        wrapper.correction_set_rainfall(&self._ptr, &var._ptr)

    @property
    def pet(self):
        var = Parameter(alloc=False)
        wrapper.correction_get_pet(&self._ptr, &var._ptr)
        return var

    @pet.setter
    def pet(self, Parameter var):
        wrapper.correction_set_pet(&self._ptr, &var._ptr)