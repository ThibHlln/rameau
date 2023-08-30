from pygardenia.wrappers.parameter cimport Parameter
from pygardenia.wrappers.pumping_res cimport PumpingReservoir
from pygardenia.wrappers.utils import convert_cytopy_pumping_res
import pygardenia as pg

cdef class Pumping:
    def __cinit__(self, bint alloc = True, **kwargs):
        if alloc:
            pumping_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False
    
    def __dealloc__(self):
        if self._destroy:
            pumping_dealloc(&self._ptr)
    
    @property
    def river(self):
        var = PumpingReservoir(alloc=False)
        pumping_get_river(&self._ptr, &var._ptr)
        return convert_cytopy_pumping_res(var)

    @river.setter
    def river(self, PumpingReservoir var):
        pumping_set_river(&self._ptr, &var._ptr)
    
    @property
    def groundwater(self):
        var = PumpingReservoir(alloc=False)
        pumping_get_groundwater(&self._ptr, &var._ptr)
        return convert_cytopy_pumping_res(var)

    @groundwater.setter
    def groundwater(self, PumpingReservoir var):
        pumping_set_groundwater(&self._ptr, &var._ptr)