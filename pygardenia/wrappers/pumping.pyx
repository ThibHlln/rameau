from pygardenia.wrappers.parameter cimport Parameter
from pygardenia.wrappers.pumping_res cimport PumpingReservoir
from pygardenia.wrappers.utils import _check_kwargs, _construct_type
cimport pygardenia.wrappers.pumping as wrapper

cdef class Pumping:
    def __cinit__(self, **kwargs):
        alloc = kwargs.get("alloc", True)
        if alloc:
            wrapper.pumping_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False
    
    def __dealloc__(self):
        if self._destroy:
            wrapper.pumping_dealloc(&self._ptr)

    def __init__(
            self,
            river: dict | PumpingReservoir = None,
            groundwater: dict | PumpingReservoir = None,
            **kwargs
        ):

        _check_kwargs(
            kwargs,
            ["river", "groundwater"]
        )

        if river is not None:
            self.river = _construct_type(river, PumpingReservoir)
        if groundwater is not None:
            self.groundwater = _construct_type(groundwater, PumpingReservoir)

    @property
    def river(self):
        var = PumpingReservoir(alloc=False)
        wrapper.pumping_get_river(&self._ptr, &var._ptr)
        return var

    @river.setter
    def river(self, PumpingReservoir var):
        wrapper.pumping_set_river(&self._ptr, &var._ptr)
    
    @property
    def groundwater(self):
        var = PumpingReservoir(alloc=False)
        wrapper.pumping_get_groundwater(&self._ptr, &var._ptr)
        return var

    @groundwater.setter
    def groundwater(self, PumpingReservoir var):
        wrapper.pumping_set_groundwater(&self._ptr, &var._ptr)