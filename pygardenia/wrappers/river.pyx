from pygardenia.wrappers.parameter cimport Parameter
cimport pygardenia.wrappers.river as wrapper
from pygardenia.wrappers._utils import _construct_type

cdef class River:
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.river_alloc(&self._ptr)
    
    def __dealloc__(self):
        if self._alloc:
            wrapper.river_dealloc(&self._ptr)

    def __init__(self,
            area=None,
            minimum_riverflow=None,
            concentration=None,
            propagation=None,
            weight=1,
        ):
        if area is not None:
            self.area = _construct_type(area, Parameter)
        if minimum_riverflow is not None:
            self.minimum_riverflow = _construct_type(minimum_riverflow, Parameter)
        if concentration is not None:
            self.concentration = _construct_type(concentration, Parameter)
        if propagation is not None:
            self.propagation = _construct_type(propagation, Parameter)

        self.weight = weight

    def __eq__(self, River other):
        return (
            self.area == other.area and
            self.minimum_riverflow == other.minimum_riverflow and
            self.concentration == other.concentration and
            self.propagation == other.propagation and
            self.weight == self.weight
        )

    @staticmethod
    cdef River _no_alloc():
        cdef River wrapper = River.__new__(River, _alloc=False)
        return wrapper

    @property
    def weight(self):
        cdef float val
        wrapper.river_get_weight(&self._ptr, &val)
        return round(val, 2)
        
    @weight.setter
    def weight(self, float val):
        wrapper.river_set_weight(&self._ptr,  &val)
    
    @property
    def area(self):
        var = Parameter._no_alloc()
        wrapper.river_get_area(&self._ptr, &var._ptr)
        return var

    @area.setter
    def area(self, Parameter var):
        wrapper.river_set_area(&self._ptr, &var._ptr)
    
    @property
    def minimum_riverflow(self):
        var = Parameter._no_alloc()
        wrapper.river_get_minimum_riverflow(&self._ptr, &var._ptr)
        return var

    @minimum_riverflow.setter
    def minimum_riverflow(self, Parameter var):
        wrapper.river_set_minimum_riverflow(&self._ptr, &var._ptr)
    
    @property
    def concentration(self):
        var = Parameter._no_alloc()
        wrapper.river_get_concentration(&self._ptr, &var._ptr)
        return var

    @concentration.setter
    def concentration(self, Parameter var):
        wrapper.river_set_concentration(&self._ptr, &var._ptr)

    @property
    def propagation(self):
        var = Parameter._no_alloc()
        wrapper.river_get_propagation(&self._ptr, &var._ptr)
        return var

    @propagation.setter
    def propagation(self, Parameter var):
        wrapper.river_set_propagation(&self._ptr, &var._ptr)