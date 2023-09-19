from pygardenia.wrappers.pumping_res cimport PumpingReservoir
from pygardenia.wrappers._utils import _construct_type
cimport pygardenia.wrappers.pumping as wrapper

cdef class Pumping:
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.pumping_alloc(&self._ptr)
    
    def __dealloc__(self):
        if self._alloc:
            wrapper.pumping_dealloc(&self._ptr)

    def __init__(self, river=None, groundwater=None):
        if river is not None:
            self.river = _construct_type(river, PumpingReservoir)
        if groundwater is not None:
            self.groundwater = _construct_type(groundwater, PumpingReservoir)

    def __eq__(self, Pumping other):
        return (
            self.river == other.river and
            self.groundwater == other.groundwater
        )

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