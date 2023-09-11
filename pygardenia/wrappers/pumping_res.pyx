from pygardenia.wrappers.parameter cimport Parameter
cimport pygardenia.wrappers.pumping_res as wrapper
from pygardenia.wrappers.utils import _check_kwargs, _construct_type

cdef class PumpingReservoir:
    def __cinit__(self, **kwargs):
        alloc = kwargs.get("alloc", True)
        if alloc:
            wrapper.pumping_res_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False
    
    def __dealloc__(self):
        if self._destroy:
            wrapper.pumping_res_dealloc(&self._ptr)

    def __init__(
            self,
            coefficient: dict | Parameter = None,
            halflife_rise: dict | Parameter = None,
            halflife_fall: dict | Parameter = None,
            **kwargs
        ):

        _check_kwargs(
            kwargs,
            ["coefficient", "halflife_rise", "halflife_fall"]
        )

        if coefficient is not None:
            self.coefficient = _construct_type(coefficient, Parameter)
        if halflife_rise is not None:
            self.halflife_rise = _construct_type(halflife_rise, Parameter)
        if halflife_fall is not None:
            self.halflife_fall = _construct_type(halflife_fall, Parameter)

    
    @property
    def coefficient(self):
        var = Parameter(alloc=False)
        wrapper.pumping_res_get_coefficient(&self._ptr, &var._ptr)
        return var

    @coefficient.setter
    def coefficient(self, Parameter var):
        wrapper.pumping_res_set_coefficient(&self._ptr, &var._ptr)
    
    @property
    def halflife_rise(self):
        var = Parameter(alloc=False)
        wrapper.pumping_res_get_halflife_rise(&self._ptr, &var._ptr)
        return var

    @halflife_rise.setter
    def halflife_rise(self, Parameter var):
        wrapper.pumping_res_set_halflife_rise(&self._ptr, &var._ptr)

    @property
    def halflife_fall(self):
        var = Parameter(alloc=False)
        wrapper.pumping_res_get_halflife_fall(&self._ptr, &var._ptr)
        return var

    @halflife_fall.setter
    def halflife_fall(self, Parameter var):
        wrapper.pumping_res_set_halflife_fall(&self._ptr, &var._ptr)