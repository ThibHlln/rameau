import numpy as np
cimport numpy as np
from numpy cimport ndarray

from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
cimport pygardenia.wrappers.states.states as wrapper

cdef class States(_BaseWrapperClass):
    __slots__ = (
        "h_thornthwaite", "h_progressive", "h_transfer",
        "h_snow", "r_snow", "h_groundwater"
    )
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.states_alloc(&self._ptr)
    
    def __dealloc__(self):
        if self._alloc:
            wrapper.states_dealloc(&self._ptr)

    def __init__(self,
            h_thornthwaite=0.0,
            h_progressive=0.0,
            h_transfer=0.0,
            h_snow=0.0,
            r_snow=0.0,
            h_groundwater=[0.0]
        ):
        self.h_thornthwaite = h_thornthwaite
        self.h_progressive = h_progressive
        self.h_transfer = h_transfer
        self.h_snow = h_snow
        self.r_snow = r_snow

        if isinstance(h_groundwater, list):
            self.h_groundwater = np.array(h_groundwater).astype(np.float32)
        elif isinstance(h_groundwater, np.ndarray):
            self.h_groundwater = h_groundwater.astype(np.float32)
        else:
            raise TypeError(f"Type {type(h_groundwater)} not allowed.")

    @staticmethod
    cdef States _no_alloc():
        cdef States wrapper = States.__new__(States, _alloc=False)
        return wrapper

    @property
    def h_thornthwaite(self):
        cdef float val
        wrapper.states_get_h_thornthwaite(&self._ptr, &val)
        return round(val, 5)
        
    @h_thornthwaite.setter
    def h_thornthwaite(self, float val):
        wrapper.states_set_h_thornthwaite(&self._ptr,  &val)

    @property
    def h_progressive(self):
        cdef float val
        wrapper.states_get_h_progressive(&self._ptr, &val)
        return round(val, 5)
        
    @h_progressive.setter
    def h_progressive(self, float val):
        wrapper.states_set_h_progressive(&self._ptr,  &val)

    @property
    def h_transfer(self):
        cdef float val
        wrapper.states_get_h_transfer(&self._ptr, &val)
        return round(val, 5)
        
    @h_transfer.setter
    def h_transfer(self, float val):
        wrapper.states_set_h_transfer(&self._ptr,  &val)

    @property
    def h_snow(self):
        cdef float val
        wrapper.states_get_h_snow(&self._ptr, &val)
        return round(val, 5)
        
    @h_snow.setter
    def h_snow(self, float val):
        wrapper.states_set_h_snow(&self._ptr,  &val)

    @property
    def r_snow(self):
        cdef float val
        wrapper.states_get_r_snow(&self._ptr, &val)
        return round(val, 5)
        
    @r_snow.setter
    def r_snow(self, float val):
        wrapper.states_set_r_snow(&self._ptr,  &val)

    @property
    def h_groundwater(self):
        cdef int d
        cdef bint alloc
        wrapper.states_get_h_groundwater_size(&self._ptr, &d, &alloc)
        cdef ndarray var = np.empty((d, ), dtype=np.float32)
        if alloc:
            wrapper.states_get_h_groundwater(&self._ptr, <float *>var.data, &d)
        return np.array(var)

    @h_groundwater.setter
    def h_groundwater(self, ndarray[float, ndim=1] val):
        cdef int d
        d = val.shape[0]
        if d > 0:
            wrapper.states_set_h_groundwater(&self._ptr, <float *>val.data, &d)
    