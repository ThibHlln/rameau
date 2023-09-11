from pygardenia.wrappers.parameter cimport Parameter
from pygardenia.wrappers.overflow cimport Overflow
cimport pygardenia.wrappers.transfer_res as wrapper
from pygardenia.wrappers.utils import _check_kwargs, _construct_type

cdef class TransferReservoir:
    def __cinit__(self, **kwargs):
        alloc = kwargs.get("alloc", True)
        if alloc:
            wrapper.transfer_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False
    
    def __dealloc__(self):
        if self._destroy:
            wrapper.transfer_dealloc(&self._ptr)

    def __init__(
            self,
            runsee: dict | Parameter = None,
            halflife: dict | Parameter = None,
            overflow: dict | Overflow = None,
            **kwargs
        ):
        super().__init__()

        _check_kwargs(
            kwargs,
            ["alloc", "runsee", "halflife", "overflow"]
        )

        if runsee is not None:
            self.runsee = _construct_type(runsee, Parameter)
        if halflife is not None:
            self.halflife = _construct_type(halflife, Parameter)
        if overflow is not None:
            self.overflow = _construct_type(overflow, Overflow)

    
    @property
    def runsee(self):
        var = Parameter(alloc=False)
        wrapper.transfer_get_runsee(&self._ptr, &var._ptr)
        return var

    @runsee.setter
    def runsee(self, Parameter var):
        wrapper.transfer_set_runsee(&self._ptr, &var._ptr)
    
    @property
    def halflife(self):
        var = Parameter(alloc=False)
        wrapper.transfer_get_halflife(&self._ptr, &var._ptr)
        return var

    @halflife.setter
    def halflife(self, Parameter var):
        wrapper.transfer_set_halflife(&self._ptr, &var._ptr)

    @property
    def overflow(self):
        var = Overflow(alloc=False)
        wrapper.transfer_get_overflow(&self._ptr, &var._ptr)
        return var

    @overflow.setter
    def overflow(self, Overflow var):
        wrapper.transfer_set_overflow(&self._ptr, &var._ptr)