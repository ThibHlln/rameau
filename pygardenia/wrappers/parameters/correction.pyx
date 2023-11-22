from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
from pygardenia.wrappers.parameters.parameter cimport Parameter
cimport pygardenia.wrappers.parameters.correction as wrapper
from pygardenia.wrappers._utils import _build_type

cdef class Correction(_BaseWrapperClass):
    __slots__ = ("area", "rainfall", "pet")
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.correction_alloc(&self._ptr)
    
    def __dealloc__(self):
        if self._alloc:
            wrapper.correction_dealloc(&self._ptr)

    def __init__(self, area=None, rainfall=None, pet=None):
        if area is not None:
            self.area = _build_type(area, Parameter)
        if rainfall is not None:
            self.rainfall = _build_type(rainfall, Parameter)
        if pet is not None:
            self.pet = _build_type(pet, Parameter)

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