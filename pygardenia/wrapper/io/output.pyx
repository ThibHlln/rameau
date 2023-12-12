import numpy as np
cimport numpy as np
from numpy cimport ndarray

from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
cimport pygardenia.wrappers.io.output as wrapper

cdef class Output(_BaseWrapperClass):
    __slots__ = ("data",)
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.output_alloc(&self._ptr)

    def __dealloc__(self):
        if self._alloc:
            wrapper.output_dealloc(&self._ptr)
    
    @staticmethod
    cdef Output _no_alloc():
        cdef Output wrapper = Output.__new__(Output, _alloc=False)
        return wrapper
    
    @property
    def data(self):
        cdef ndarray d = np.empty((2, ), np.int32)
        cdef bint alloc
        wrapper.output_get_data_size(&self._ptr, <int *> d.data, &alloc)
        cdef ndarray var = np.zeros(tuple(d), dtype=np.float32, order='F')
        if alloc:
            wrapper.output_get_data(&self._ptr, <int *> d.data, <float *> var.data)
        return np.array(var)

    @data.setter
    def data(self, ndarray[float, ndim=2] var):
        var = np.asfortranarray(var)
        cdef ndarray d = np.empty((var.ndim, ), dtype=np.int32)
        if var.size != 0:
            for i in range(var.ndim):
                d[i] = np.int32(var.shape[i])
            wrapper.output_set_data(&self._ptr, <int *> d.data, <float *> var.data)