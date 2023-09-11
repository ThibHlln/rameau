from numpy cimport ndarray
import numpy as np
cimport numpy as np
from pygardenia.wrappers.utils import _check_kwargs
cimport pygardenia.wrappers.meteo as wrapper

cdef class Meteo:
    def __cinit__(self, **kwargs):
        alloc = kwargs.get("alloc", True)
        if alloc:
            wrapper.meteo_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False
    
    def __dealloc__(self):
        if self._destroy:
            wrapper.meteo_dealloc(&self._ptr)

    def __init__(
            self,
            zones: list[int | float] | np.ndarray[int | float] = None,
            weights: list[int | float] | np.ndarray[int | float] = None,
            **kwargs
        ):
        super().__init__()

        _check_kwargs(
            kwargs,
            ["zones", "weights"]
        )

        if isinstance(zones, list):
            self.zones = np.array(zones).astype(np.int32)
        elif isinstance(zones, np.ndarray):
            self.zones = zones.astype(np.int32)

        if isinstance(weights, list):
            self.weights = np.array(weights).astype(np.float32)
        elif isinstance(weights, np.ndarray):
            self.weights = weights.astype(np.float32)

    @property
    def zones(self):
        cdef int d
        cdef bint alloc
        wrapper.meteo_get_zones_size(&self._ptr, &d, &alloc)
        cdef ndarray var = np.empty((d, ), dtype=np.int32)
        if alloc:
            wrapper.meteo_get_zones(&self._ptr, <int *>var.data, &d)
        return np.array(var).astype(np.float64)

    @zones.setter
    def zones(self, ndarray[int, ndim=1] val):
        cdef int d
        d = val.shape[0]
        wrapper.meteo_set_zones(&self._ptr, <int *> val.data, &d)
    
    @property
    def weights(self):
        cdef int d
        cdef bint alloc
        wrapper.meteo_get_weights_size(&self._ptr, &d, &alloc)
        cdef ndarray var = np.empty((d, ), dtype=np.float32)
        if alloc:
            wrapper.meteo_get_weights(&self._ptr, <float *>var.data, &d)
        return np.array(var).astype(np.float64)

    @weights.setter
    def weights(self, ndarray[float, ndim=1] val):
        cdef int d
        d = val.shape[0]
        wrapper.meteo_set_weights(&self._ptr, <float *>val.data, &d)
    