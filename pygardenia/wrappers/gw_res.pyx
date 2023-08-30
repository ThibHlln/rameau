from pygardenia.wrappers.parameter cimport Parameter
from pygardenia.wrappers.overflow cimport Overflow
import pygardenia as pg
from pygardenia.wrappers.utils import (
    convert_cytopy_param,
    convert_cytopy_overflow
)

cdef class GroundwaterReservoir:
    def __cinit__(self, bint alloc = True, **kwargs):
        if alloc:
            gw_res_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False
    
    def __dealloc__(self):
        if self._destroy:
            gw_res_dealloc(&self._ptr)
    
    @property
    def halflife_baseflow(self):
        var = Parameter(alloc=False)
        gw_res_get_halflife_baseflow(&self._ptr, &var._ptr)
        return convert_cytopy_param(var)

    @halflife_baseflow.setter
    def halflife_baseflow(self, Parameter var):
        gw_res_set_halflife_baseflow(&self._ptr, &var._ptr)

    @property
    def halflife_drainage(self):
        var = Parameter(alloc=False)
        gw_res_get_halflife_drainage(&self._ptr, &var._ptr)
        return convert_cytopy_param(var)

    @halflife_drainage.setter
    def halflife_drainage(self, Parameter var):
        gw_res_set_halflife_drainage(&self._ptr, &var._ptr)

    @property
    def exchanges(self):
        var = Parameter(alloc=False)
        gw_res_get_exchanges(&self._ptr, &var._ptr)
        return convert_cytopy_param(var)

    @exchanges.setter
    def exchanges(self, Parameter var):
        gw_res_set_exchanges(&self._ptr, &var._ptr)

    @property
    def overflow(self):
        var = Overflow(alloc=False)
        gw_res_get_overflow(&self._ptr, &var._ptr)
        return convert_cytopy_overflow(var)

    @overflow.setter
    def overflow(self, Overflow var):
        gw_res_set_overflow(&self._ptr, &var._ptr)