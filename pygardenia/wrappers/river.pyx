from pygardenia.wrappers.parameter cimport Parameter
cimport pygardenia.wrappers.river as wrapper
from pygardenia.wrappers.utils import _check_kwargs, _construct_type

cdef class River:
    def __cinit__(self, **kwargs):
        alloc = kwargs.get("alloc", True)
        if alloc:
            wrapper.river_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False
    
    def __dealloc__(self):
        if self._destroy:
            wrapper.river_dealloc(&self._ptr)

    def __init__(
            self,
            area: dict | Parameter = None,
            minimum_riverflow: dict | Parameter = None,
            concentration: dict | Parameter = None,
            propagation: dict | Parameter = None,
            weight : int | float = None,
            **kwargs
        ):

        _check_kwargs(
            kwargs,
            ["alloc", "area", "minimum_riverflow", "concentration", "propagation"]
        )

        if area is not None:
            self.area = _construct_type(area, Parameter)
        if minimum_riverflow is not None:
            self.minimum_riverflow = _construct_type(minimum_riverflow, Parameter)
        if concentration is not None:
            self.concentration = _construct_type(concentration, Parameter)
        if propagation is not None:
            self.propagation = _construct_type(propagation, Parameter)

        if isinstance(weight, (int, float)):
            self.weight = float(weight)

    @property
    def weight(self):
        cdef float val
        wrapper.river_get_weight(&self._ptr, &val)
        return val
        
    @weight.setter
    def weight(self, float val):
        wrapper.river_set_weight(&self._ptr,  &val)
    
    @property
    def area(self):
        var = Parameter(alloc=False)
        wrapper.river_get_area(&self._ptr, &var._ptr)
        return var

    @area.setter
    def area(self, Parameter var):
        wrapper.river_set_area(&self._ptr, &var._ptr)
    
    @property
    def minimum_riverflow(self):
        var = Parameter(alloc=False)
        wrapper.river_get_minimum_riverflow(&self._ptr, &var._ptr)
        return var

    @minimum_riverflow.setter
    def minimum_riverflow(self, Parameter var):
        wrapper.river_set_minimum_riverflow(&self._ptr, &var._ptr)
    
    @property
    def concentration(self):
        var = Parameter(alloc=False)
        wrapper.river_get_concentration(&self._ptr, &var._ptr)
        return var

    @concentration.setter
    def concentration(self, Parameter var):
        wrapper.river_set_concentration(&self._ptr, &var._ptr)

    @property
    def propagation(self):
        var = Parameter(alloc=False)
        wrapper.river_get_propagation(&self._ptr, &var._ptr)
        return var

    @propagation.setter
    def propagation(self, Parameter var):
        wrapper.river_set_propagation(&self._ptr, &var._ptr)