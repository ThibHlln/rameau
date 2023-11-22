import numpy as np
cimport numpy as np
from numpy cimport ndarray 
from libc.stdlib cimport malloc, free

from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
from pygardenia.wrappers.io.output cimport Output
cimport pygardenia.wrappers.forecast.forecast_output_control as wrapper
from pygardenia.wrappers.datetime_f cimport Datetime_f

cdef class ForecastOutputControl(_BaseWrapperClass):
    __slots__ = (
        "dates", "riverflow", "watertable"
    )
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.forecast_output_control_alloc(&self._ptr)

    def __dealloc__(self):
        if self._alloc:
            wrapper.forecast_output_control_dealloc(&self._ptr)
    
    @staticmethod
    cdef ForecastOutputControl _no_alloc():
        cdef ForecastOutputControl wrapper = ForecastOutputControl.__new__(ForecastOutputControl, _alloc=False)
        return wrapper

    @property
    def dates(self):
        cdef int d
        cdef bint alloc
        wrapper.forecast_output_control_get_dates_size(&self._ptr, &d, &alloc)
        cdef ndarray arr = np.empty((d,), dtype=object)
        cdef void **ptr1 = <void **> malloc(d * sizeof(void *))
        if not ptr1:
            raise Exception("malloc failed!")
        if alloc:
            wrapper.forecast_output_control_get_dates(&self._ptr, ptr1, &d)
            for i in range(d):
                t1 = Datetime_f._no_alloc()
                t1._ptr = ptr1[i]
                arr[i] = t1.getDatetime()
        free(ptr1)
        cdef ndarray arr1 = np.reshape(arr, (d))
        return arr1

    @property
    def riverflow(self):
        cdef int d
        cdef bint alloc
        wrapper.forecast_output_control_get_riverflow_size(&self._ptr, &d, &alloc)
        cdef ndarray var = np.empty((d,), dtype=object)
        cdef void **ptr1 = <void **> malloc(d * sizeof(void *))
        if not ptr1:
            raise Exception("malloc failed!")
        if alloc:
            wrapper.forecast_output_control_get_riverflow(&self._ptr, ptr1, &d)
            for i in range(d):
                t1 = Output._no_alloc()
                t1._ptr = ptr1[i]
                var[i] = t1
        free(ptr1)
        return np.array(var)

    @property
    def watertable(self):
        cdef int d
        cdef bint alloc
        wrapper.forecast_output_control_get_watertable_size(&self._ptr, &d, &alloc)
        cdef ndarray var = np.empty((d,), dtype=object)
        cdef void **ptr1 = <void **> malloc(d * sizeof(void *))
        if not ptr1:
            raise Exception("malloc failed!")
        if alloc:
            wrapper.forecast_output_control_get_watertable(&self._ptr, ptr1, &d)
            for i in range(d):
                t1 = Output._no_alloc()
                t1._ptr = ptr1[i]
                var[i] = t1
        free(ptr1)
        return np.array(var)
