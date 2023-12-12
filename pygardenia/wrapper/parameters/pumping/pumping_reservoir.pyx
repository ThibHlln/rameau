from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
from pygardenia.wrappers.parameters.parameter cimport Parameter
cimport pygardenia.wrappers.parameters.pumping.pumping_reservoir as wrapper
from pygardenia.wrappers._utils import _build_type

cdef class PumpingReservoir(_BaseWrapperClass):
    __slots__ =("coefficient", "halflife_rise", "halflife_fall")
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
            self.coefficient = _build_type(coefficient, Parameter)
        if halflife_rise is not None:
            self.halflife_rise = _build_type(halflife_rise, Parameter)
        if halflife_fall is not None:
            self.halflife_fall = _build_type(halflife_fall, Parameter)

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