from pygardenia.wrappers.parameter cimport Parameter
from pygardenia.wrappers.overflow cimport Overflow
import pygardenia as pg
from pygardenia.wrappers.utils import (
    convert_cytopy_param,
    convert_cytopy_overflow
)

cdef class TransferReservoir:
    def __cinit__(self, bint alloc = True, **kwargs):
        if alloc:
            transfer_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False
    
    def __dealloc__(self):
        if self._destroy:
            transfer_dealloc(&self._ptr)
    
    @property
    def runsee(self):
        var = Parameter(alloc=False)
        transfer_get_runsee(&self._ptr, &var._ptr)
        return convert_cytopy_param(var)

    @runsee.setter
    def runsee(self, Parameter var):
        transfer_set_runsee(&self._ptr, &var._ptr)
    
    @property
    def halflife(self):
        var = Parameter(alloc=False)
        transfer_get_halflife(&self._ptr, &var._ptr)
        return convert_cytopy_param(var)

    @halflife.setter
    def halflife(self, Parameter var):
        transfer_set_halflife(&self._ptr, &var._ptr)

    @property
    def overflow(self):
        var = Overflow(alloc=False)
        transfer_get_overflow(&self._ptr, &var._ptr)
        return convert_cytopy_overflow(var)

    @overflow.setter
    def overflow(self, Overflow var):
        transfer_set_overflow(&self._ptr, &var._ptr)