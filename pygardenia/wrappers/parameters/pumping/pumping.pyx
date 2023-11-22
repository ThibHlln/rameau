from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
from pygardenia.wrappers.parameters.pumping.pumping_reservoir cimport PumpingReservoir
from pygardenia.wrappers._utils import _build_type
cimport pygardenia.wrappers.parameters.pumping.pumping as wrapper

cdef class Pumping(_BaseWrapperClass):
    __slots__ = ("river", "groundwater")
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.pumping_alloc(&self._ptr)
    
    def __dealloc__(self):
        if self._alloc:
            wrapper.pumping_dealloc(&self._ptr)

    def __init__(self, river=None, groundwater=None):
        if river is not None:
            self.river = _build_type(river, PumpingReservoir)
        if groundwater is not None:
            self.groundwater = _build_type(groundwater, PumpingReservoir)

    @staticmethod
    cdef Pumping _no_alloc():
        cdef Pumping wrapper = Pumping.__new__(Pumping, _alloc=False)
        return wrapper

    @property
    def river(self):
        var = PumpingReservoir._no_alloc()
        wrapper.pumping_get_river(&self._ptr, &var._ptr)
        return var

    @river.setter
    def river(self, PumpingReservoir var):
        wrapper.pumping_set_river(&self._ptr, &var._ptr)
    
    @property
    def groundwater(self):
        var = PumpingReservoir._no_alloc()
        wrapper.pumping_get_groundwater(&self._ptr, &var._ptr)
        return var

    @groundwater.setter
    def groundwater(self, PumpingReservoir var):
        wrapper.pumping_set_groundwater(&self._ptr, &var._ptr)