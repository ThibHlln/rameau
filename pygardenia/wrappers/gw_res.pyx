from pygardenia.wrappers.parameter cimport Parameter
from pygardenia.wrappers.overflow cimport Overflow
from pygardenia.wrappers._utils import _construct_type
cimport pygardenia.wrappers.gw_res as wrapper

cdef class GroundwaterReservoir:
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.gw_res_alloc(&self._ptr)
    
    def __dealloc__(self):
        if self._alloc:
            wrapper.gw_res_dealloc(&self._ptr)

    def __init__(
            self,
            halflife_baseflow=None,
            halflife_drainage=None,
            exchanges=None,
            overflow=None,
        ):

        if halflife_baseflow is not None:
            self.halflife_baseflow = _construct_type(halflife_baseflow, Parameter)
        if halflife_drainage is not None:
            self.halflife_drainage = _construct_type(halflife_drainage, Parameter)
        if exchanges is not None:
            self.exchanges = _construct_type(exchanges, Parameter)
        if overflow is not None:
            self.overflow = _construct_type(overflow, Overflow)

    def __eq__(self, GroundwaterReservoir other):
        return (
            self.halflife_baseflow == other.halflife_baseflow and
            self.halflife_drainage == other.halflife_drainage and
            self.exchanges == other.exchanges and
            self.overflow == other.overflow
        )

    
    @staticmethod
    cdef GroundwaterReservoir _no_alloc():
        cdef GroundwaterReservoir wrapper = GroundwaterReservoir.__new__(GroundwaterReservoir, _alloc=False)
        return wrapper
    
    @property
    def halflife_baseflow(self):
        var = Parameter._no_alloc()
        wrapper.gw_res_get_halflife_baseflow(&self._ptr, &var._ptr)
        return var

    @halflife_baseflow.setter
    def halflife_baseflow(self, Parameter var):
        wrapper.gw_res_set_halflife_baseflow(&self._ptr, &var._ptr)

    @property
    def halflife_drainage(self):
        var = Parameter._no_alloc()
        wrapper.gw_res_get_halflife_drainage(&self._ptr, &var._ptr)
        return var

    @halflife_drainage.setter
    def halflife_drainage(self, Parameter var):
        wrapper.gw_res_set_halflife_drainage(&self._ptr, &var._ptr)

    @property
    def exchanges(self):
        var = Parameter._no_alloc()
        wrapper.gw_res_get_exchanges(&self._ptr, &var._ptr)
        return var

    @exchanges.setter
    def exchanges(self, Parameter var):
        wrapper.gw_res_set_exchanges(&self._ptr, &var._ptr)

    @property
    def overflow(self):
        var = Overflow._no_alloc()
        wrapper.gw_res_get_overflow(&self._ptr, &var._ptr)
        return var

    @overflow.setter
    def overflow(self, Overflow var):
        wrapper.gw_res_set_overflow(&self._ptr, &var._ptr)