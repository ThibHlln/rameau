from pygardenia.wrappers.parameter cimport Parameter
from pygardenia.wrappers.overflow cimport Overflow
cimport pygardenia.wrappers.transfer_res as wrapper
from pygardenia.wrappers._utils import _construct_type

cdef class TransferReservoir:
    def __cinit__(self, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.transfer_alloc(&self._ptr)
    
    def __dealloc__(self):
        if self._alloc:
            wrapper.transfer_dealloc(&self._ptr)

    def __init__(self, runsee=None, halflife=None, overflow=None):
        if runsee is not None:
            self.runsee = _construct_type(runsee, Parameter)
        if halflife is not None:
            self.halflife = _construct_type(halflife, Parameter)
        if overflow is not None:
            self.overflow = _construct_type(overflow, Overflow)

    def __eq__(self, TransferReservoir other):
        return (
            self.runsee == other.runsee and
            self.halflife == other.halflife and
            self.overflow == other.overflow
        )

    @staticmethod
    cdef TransferReservoir _no_alloc():
        cdef TransferReservoir wrapper = TransferReservoir.__new__(TransferReservoir, _alloc=False)
        return wrapper
    
    @property
    def runsee(self):
        var = Parameter._no_alloc()
        wrapper.transfer_get_runsee(&self._ptr, &var._ptr)
        return var

    @runsee.setter
    def runsee(self, Parameter var):
        wrapper.transfer_set_runsee(&self._ptr, &var._ptr)
    
    @property
    def halflife(self):
        var = Parameter._no_alloc()
        wrapper.transfer_get_halflife(&self._ptr, &var._ptr)
        return var

    @halflife.setter
    def halflife(self, Parameter var):
        wrapper.transfer_set_halflife(&self._ptr, &var._ptr)

    @property
    def overflow(self):
        var = Overflow._no_alloc()
        wrapper.transfer_get_overflow(&self._ptr, &var._ptr)
        return var

    @overflow.setter
    def overflow(self, Overflow var):
        wrapper.transfer_set_overflow(&self._ptr, &var._ptr)