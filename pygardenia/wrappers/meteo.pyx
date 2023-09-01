from numpy cimport ndarray
import numpy as np
cimport numpy as np

cdef class Meteo:
    def __cinit__(self, bint alloc = True, **kwargs):
        if alloc:
            meteo_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False
    
    def __dealloc__(self):
        if self._destroy:
            meteo_dealloc(&self._ptr)

    @property
    def zones(self):
        cdef int d
        cdef bint alloc
        meteo_get_zones_size(&self._ptr, &d, &alloc)
        cdef ndarray var = np.empty((d, ), dtype=np.int32)
        if alloc:
            meteo_get_zones(&self._ptr, <int *>var.data, &d)
        return np.array(var).astype(np.float64)

    @zones.setter
    def zones(self, ndarray[int, ndim=1] val):
        cdef int d
        d = val.shape[0]
        meteo_set_zones(&self._ptr, <int *> val.data, &d)
    
    @property
    def weights(self):
        cdef int d
        cdef bint alloc
        meteo_get_weights_size(&self._ptr, &d, &alloc)
        cdef ndarray var = np.empty((d, ), dtype=np.float32)
        if alloc:
            meteo_get_weights(&self._ptr, <float *>var.data, &d)
        return np.array(var).astype(np.float64)

    @weights.setter
    def weights(self, ndarray[float, ndim=1] val):
        cdef int d
        d = val.shape[0]
        meteo_set_weights(&self._ptr, <float *>val.data, &d)
    