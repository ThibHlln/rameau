from pygardenia.wrappers.parameter cimport Parameter
from pygardenia.wrappers.overflow cimport Overflow
from pygardenia.wrappers.utils import _check_kwargs, _construct_type
cimport pygardenia.wrappers.gw_res as wrapper

cdef class GroundwaterReservoir:
    def __cinit__(self, **kwargs):
        alloc = kwargs.get("alloc", True)
        if alloc:
            wrapper.gw_res_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False
    
    def __dealloc__(self):
        if self._destroy:
            wrapper.gw_res_dealloc(&self._ptr)

    def __init__(
            self,
            halflife_baseflow: dict | Parameter = None,
            halflife_drainage: dict | Parameter = None,
            exchanges: dict | Parameter = None,
            overflow: dict | Overflow = None,
            **kwargs
        ):

        _check_kwargs(
            kwargs,
            ["halflife_baseflow", "halflife_drainage", "exchanges", "overflow"]
        )

        if halflife_baseflow is not None:
            self.halflife_baseflow = _construct_type(halflife_baseflow, Parameter)
        if halflife_drainage is not None:
            self.halflife_drainage = _construct_type(halflife_drainage, Parameter)
        if exchanges is not None:
            self.exchanges = _construct_type(exchanges, Parameter)
        if overflow is not None:
            self.overflow = _construct_type(overflow, Overflow)
    
    @property
    def halflife_baseflow(self):
        var = Parameter(alloc=False)
        wrapper.gw_res_get_halflife_baseflow(&self._ptr, &var._ptr)
        return var

    @halflife_baseflow.setter
    def halflife_baseflow(self, Parameter var):
        wrapper.gw_res_set_halflife_baseflow(&self._ptr, &var._ptr)

    @property
    def halflife_drainage(self):
        var = Parameter(alloc=False)
        wrapper.gw_res_get_halflife_drainage(&self._ptr, &var._ptr)
        return var

    @halflife_drainage.setter
    def halflife_drainage(self, Parameter var):
        wrapper.gw_res_set_halflife_drainage(&self._ptr, &var._ptr)

    @property
    def exchanges(self):
        var = Parameter(alloc=False)
        wrapper.gw_res_get_exchanges(&self._ptr, &var._ptr)
        return var

    @exchanges.setter
    def exchanges(self, Parameter var):
        wrapper.gw_res_set_exchanges(&self._ptr, &var._ptr)

    @property
    def overflow(self):
        var = Overflow(alloc=False)
        wrapper.gw_res_get_overflow(&self._ptr, &var._ptr)
        return var

    @overflow.setter
    def overflow(self, Overflow var):
        wrapper.gw_res_set_overflow(&self._ptr, &var._ptr)