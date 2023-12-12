import numpy as np
cimport numpy as np
from numpy cimport ndarray

from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
from pygardenia.wrappers.parameters.parameter cimport Parameter
cimport pygardenia.wrappers.parameters.river as wrapper
from pygardenia.wrappers._utils import _build_type

cdef class River(_BaseWrapperClass):
    __slots__ = (
        "area", "minimum_riverflow", "concentration",
        "propagation", "weight", "obslim"
    )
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
            obslim=[0.0, 0.0]
        ):
        if area is not None:
            self.area = _build_type(area, Parameter)
        if minimum_riverflow is not None:
            self.minimum_riverflow = _build_type(minimum_riverflow, Parameter)
        if concentration is not None:
            self.concentration = _build_type(concentration, Parameter)
        if propagation is not None:
            self.propagation = _build_type(propagation, Parameter)
        
        if isinstance(obslim, (list, tuple)):
            obslim = np.array(obslim).astype(np.float32)
        elif isinstance(obslim, np.ndarray):
            obslim = obslim.astype(np.float32)
        else:
            raise TypeError("Obslim")
        self.obslim = obslim

        self.weight = weight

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

    @property
    def obslim(self):
        cdef ndarray var = np.empty((2, ), dtype=np.float32)
        wrapper.river_get_obslim(&self._ptr, <float *> var.data)
        return var

    @obslim.setter
    def obslim(self, ndarray[float, ndim=1] var):
        if len(var) == 2:
            wrapper.river_set_obslim(&self._ptr, <float *> var.data)
        else:
            raise TypeError(f"Size should be 2")