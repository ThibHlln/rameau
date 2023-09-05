import numpy as np
cimport numpy as np
from numpy cimport ndarray

cdef class Output:
    def __cinit__(self, bint alloc = True):
        if alloc:
            output_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False

    def __dealloc__(self):
        if self._destroy:
            output_dealloc(&self._ptr)
    
    @property
    def data(self):
        cdef ndarray d = np.empty((2, ), np.int32)
        cdef bint alloc
        output_get_data_size(&self._ptr, <int *> d.data, &alloc)
        cdef ndarray var = np.zeros(tuple(d), dtype=np.float32, order='F')
        if alloc:
            output_get_data(&self._ptr, <int *> d.data, <float *> var.data)
        return np.array(var)