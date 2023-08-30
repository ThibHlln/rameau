from pygardenia.wrappers.parameter cimport Parameter
import pygardenia as pg
from pygardenia.wrappers.utils import convert_cytopy_param

cdef class ProgressiveReservoir:
    def __cinit__(self, bint alloc = True, **kwargs):
        if alloc:
            edijatno_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False
    
    def __dealloc__(self):
        if self._destroy:
            edijatno_dealloc(&self._ptr)
    
    @property
    def capacity(self):
        var = Parameter(alloc=False)
        edijatno_get_capacity(&self._ptr, &var._ptr)
        return convert_cytopy_param(var)

    @capacity.setter
    def capacity(self, Parameter var):
        edijatno_set_capacity(&self._ptr, &var._ptr)
    
    @property
    def pet_decrease(self):
        cdef bint var
        edijatno_get_pet_decrease(&self._ptr, &var)
        return var

    @pet_decrease.setter
    def pet_decrease(self, bint var):
        edijatno_set_pet_decrease(&self._ptr, &var)
    