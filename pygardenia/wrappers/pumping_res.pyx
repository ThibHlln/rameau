from pygardenia.wrappers.parameter cimport Parameter
cimport pygardenia.wrappers.pumping_res as wrapper
from pygardenia.wrappers._utils import _construct_type

cdef class PumpingReservoir:
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.pumping_res_alloc(&self._ptr)
    
    def __dealloc__(self):
        if self._alloc:
            wrapper.pumping_res_dealloc(&self._ptr)

    def __init__(
            self,
            coefficient=None,
            halflife_rise=None,
            halflife_fall=None
        ):

        if coefficient is not None:
            self.coefficient = _construct_type(coefficient, Parameter)
        if halflife_rise is not None:
            self.halflife_rise = _construct_type(halflife_rise, Parameter)
        if halflife_fall is not None:
            self.halflife_fall = _construct_type(halflife_fall, Parameter)

    def __eq__(self, PumpingReservoir other):
        return (
            self.coefficient == other.coefficient and
            self.halflife_rise == other.halflife_rise and
            self.halflife_fall == other.halflife_fall
        )

    @staticmethod
    cdef PumpingReservoir _no_alloc():
        cdef PumpingReservoir wrapper = PumpingReservoir.__new__(PumpingReservoir, _alloc=False)
        return wrapper
    
    @property
    def coefficient(self):
        var = Parameter._no_alloc()
        wrapper.pumping_res_get_coefficient(&self._ptr, &var._ptr)
        return var

    @coefficient.setter
    def coefficient(self, Parameter var):
        wrapper.pumping_res_set_coefficient(&self._ptr, &var._ptr)
    
    @property
    def halflife_rise(self):
        var = Parameter._no_alloc()
        wrapper.pumping_res_get_halflife_rise(&self._ptr, &var._ptr)
        return var

    @halflife_rise.setter
    def halflife_rise(self, Parameter var):
        wrapper.pumping_res_set_halflife_rise(&self._ptr, &var._ptr)

    @property
    def halflife_fall(self):
        var = Parameter._no_alloc()
        wrapper.pumping_res_get_halflife_fall(&self._ptr, &var._ptr)
        return var

    @halflife_fall.setter
    def halflife_fall(self, Parameter var):
        wrapper.pumping_res_set_halflife_fall(&self._ptr, &var._ptr)