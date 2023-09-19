from pygardenia.wrappers.parameter cimport Parameter
cimport pygardenia.wrappers.correction as wrapper
from pygardenia.wrappers._utils import _construct_type

cdef class Correction:
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.correction_alloc(&self._ptr)
    
    def __dealloc__(self):
        if self._alloc:
            wrapper.correction_dealloc(&self._ptr)

    def __init__(self, area=None, rainfall=None, pet=None):
        if area is not None:
            self.area = _construct_type(area, Parameter)
        if rainfall is not None:
            self.rainfall = _construct_type(rainfall, Parameter)
        if pet is not None:
            self.pet = _construct_type(pet, Parameter)

    def __eq__(self, Correction other):
        return (
            self.area == other.area and
            self.pet == other.pet and
            self.rainfall == other.rainfall
        )

    @staticmethod
    cdef Correction _no_alloc():
        cdef Correction wrapper = Correction.__new__(Correction, _alloc=False)
        return wrapper
    
    @property
    def area(self):
        var = Parameter._no_alloc()
        wrapper.correction_get_area(&self._ptr, &var._ptr)
        return var

    @area.setter
    def area(self, Parameter var):
        wrapper.correction_set_area(&self._ptr, &var._ptr)
    
    @property
    def rainfall(self):
        var = Parameter._no_alloc()
        wrapper.correction_get_rainfall(&self._ptr, &var._ptr)
        return var

    @rainfall.setter
    def rainfall(self, Parameter var):
        wrapper.correction_set_rainfall(&self._ptr, &var._ptr)

    @property
    def pet(self):
        var = Parameter._no_alloc()
        wrapper.correction_get_pet(&self._ptr, &var._ptr)
        return var

    @pet.setter
    def pet(self, Parameter var):
        wrapper.correction_set_pet(&self._ptr, &var._ptr)