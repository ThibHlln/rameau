import numpy as np
from numpy cimport ndarray
cimport numpy as np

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
        cdef ndarray arr_size = np.empty((2, ), int)
        cdef bint alloc
        output_get_data_size(&self._ptr, <int *> arr_size.data, &alloc)
        cdef ndarray var = np.zeros(tuple(arr_size), dtype=np.float32, order='F')
        if alloc:
            output_get_data(&self._ptr, <int *> arr_size.data, <float *> var.data)
        return np.array(var)