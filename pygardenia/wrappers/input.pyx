import numpy as np
import pandas as pd
from numpy cimport ndarray, float32_t, int32_t
cimport numpy as np
from pygardenia.wrappers.datetime_f cimport Datetime_f
from libc.stdlib cimport malloc, free

cdef class Input:
    def __cinit__(self, bint alloc=True, *args, **kwargs):
        if alloc:
            input_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False
    
    def __dealloc__(self):
        if self._destroy:
            input_dealloc(&self._ptr)
    
    @property
    def nbasin(self):
        cdef int val
        input_get_nbasin(&self._ptr, &val)
        return val
        
    @nbasin.setter
    def nbasin(self, int val):
        input_set_nbasin(&self._ptr,  &val)

    @property
    def ntimestep(self):
        cdef int val
        input_get_ntimestep(&self._ptr, &val)
        return val
        
    @ntimestep.setter
    def ntimestep(self, int val):
        input_set_ntimestep(&self._ptr,  &val)

    @property
    def data(self):
        cdef ndarray arr_size = np.empty((2, ), np.int32)
        cdef bint alloc
        input_get_data_size(&self._ptr, <int32_t *> arr_size.data, &alloc)
        cdef ndarray var = np.empty(tuple(arr_size), dtype=np.float32)
        if alloc:
            input_get_data(&self._ptr, <int32_t *> arr_size.data, <float32_t *> var.data)
        if any(arr_size  == 0):
            raise Exception("0-size data not allowed.")
        return np.array(var)
    
    @data.setter
    def data(self, var):
        var = var.astype(np.float32)
        self._data(var)

    def _data(self, ndarray[float32_t, ndim=2] var):
        cdef ndarray arr_size = np.empty((var.ndim, ), np.int32)
        for i in range(var.ndim):
            arr_size[i] = np.int32(var.shape[i])
        input_set_data(&self._ptr, <int32_t *> arr_size.data, <float32_t *> var.data)
    

    @property
    def dates(self):
        cdef int arr_size
        cdef bint alloc
        input_get_dates_size(&self._ptr, &arr_size, &alloc)
        cdef ndarray arr = np.empty((arr_size,), dtype=object)
        cdef void **ptr1 = <void **> malloc(arr_size * sizeof(void *))
        if not ptr1:
            raise Exception("Malloc failed.")
        if alloc:
            input_get_dates(&self._ptr, ptr1, &arr_size)
            for i in range(arr_size):
                t1 = Datetime_f(alloc=False)
                t1._ptr = ptr1[i]
                arr[i] = t1.getDatetime()
            free(ptr1)
        cdef ndarray arr1 = np.reshape(arr, (arr_size))
        return pd.DatetimeIndex(arr1)
    
    @dates.setter
    def dates(self, values):
        cdef int arr_size
        arr_size = values.shape[0]
        cdef void **ptr1 = <void **> malloc(arr_size * sizeof(void *))
        _ = []
        for i in range(arr_size):
            t1 = Datetime_f()
            t1.setDatetime(values[i])
            ptr1[i] = t1._ptr
            _.append(t1)
        input_set_dates(&self._ptr, ptr1, &arr_size)
        free(ptr1)
    