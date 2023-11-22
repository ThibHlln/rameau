import numpy as np
cimport numpy as np
import pandas as pd
from numpy cimport ndarray
from libc.stdlib cimport malloc, free

from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
from pygardenia.wrappers.datetime_f cimport Datetime_f
cimport pygardenia.wrappers.io.input as wrapper

cdef class Input(_BaseWrapperClass):
    __slots__ = ("data", "nbasin", "ntimestep", "dates", "nodata")
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.input_alloc(&self._ptr)
    
    def __dealloc__(self):
        if self._alloc:
            wrapper.input_dealloc(&self._ptr)

    def __init__(self, data, dates=None, nodata=-2):
        if not isinstance(data, np.ndarray):
            raise TypeError(f"Type {type(data)} not allowed.")

        self.data = data.astype(np.float32)
        self.nbasin = self.data.shape[1]
        self.ntimestep = self.data.shape[0]
        self.nodata = nodata
        
        if dates is None:
            self.dates = pd.date_range(
                "1900-1-1", periods=self.ntimestep, freq="D"
            )
        else:
            if not isinstance(dates, pd.DatetimeIndex):
                raise TypeError(f"Type {type(dates)} not allowed.")
            self.dates = dates
        
        if self.dates.shape[0] != self.ntimestep:
            raise ValueError("Shapes mismatch.")

    @staticmethod
    cdef Input _no_alloc():
        cdef Input wrapper = Input.__new__(Input, _alloc=False)
        return wrapper

    @property
    def nodata(self):
        cdef int val
        wrapper.input_get_nodata(&self._ptr, &val)
        return val
        
    @nodata.setter
    def nodata(self, int val):
        wrapper.input_set_nodata(&self._ptr,  &val)
    
    @property
    def nbasin(self):
        cdef int val
        wrapper.input_get_nbasin(&self._ptr, &val)
        return val
        
    @nbasin.setter
    def nbasin(self, int val):
        wrapper.input_set_nbasin(&self._ptr,  &val)

    @property
    def ntimestep(self):
        cdef int val
        wrapper.input_get_ntimestep(&self._ptr, &val)
        return val
        
    @ntimestep.setter
    def ntimestep(self, int val):
        wrapper.input_set_ntimestep(&self._ptr,  &val)

    @property
    def data(self):
        cdef ndarray d = np.empty((2, ), dtype=np.int32)
        cdef bint alloc
        wrapper.input_get_data_size(&self._ptr, <int *> d.data, &alloc)
        cdef ndarray var = np.empty(tuple(d), dtype=np.float32, order='F')
        if alloc:
            wrapper.input_get_data(&self._ptr, <int *> d.data, <float *> var.data)
        return np.array(var)

    @data.setter
    def data(self, ndarray[float, ndim=2] var):
        var = np.asfortranarray(var)
        cdef ndarray d = np.empty((var.ndim, ), dtype=np.int32)
        if (var.size != 0):
            for i in range(var.ndim):
                d[i] = np.int32(var.shape[i])
            wrapper.input_set_data(&self._ptr, <int *> d.data, <float *> var.data)
    
    @property
    def dates(self):
        cdef int arr_size
        cdef bint alloc
        wrapper.input_get_dates_size(&self._ptr, &arr_size, &alloc)
        cdef ndarray arr = np.empty((arr_size,), dtype=object)
        cdef void **ptr1 = <void **> malloc(arr_size * sizeof(void *))
        if not ptr1:
            raise Exception("Malloc failed.")
        if alloc:
            wrapper.input_get_dates(&self._ptr, ptr1, &arr_size)
            for i in range(arr_size):
                t1 = Datetime_f._no_alloc()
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
        if arr_size > 0:
            for i in range(arr_size):
                t1 = Datetime_f()
                t1.setDatetime(values[i])
                ptr1[i] = t1._ptr
                _.append(t1)
            wrapper.input_set_dates(&self._ptr, ptr1, &arr_size)
        free(ptr1)
    