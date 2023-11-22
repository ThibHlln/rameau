import numpy as np
cimport numpy as np
from numpy cimport ndarray 
from libc.stdlib cimport malloc, free

from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
from pygardenia.wrappers.utils.criteria cimport CriteriaGroundwater, CriteriaRiverflow
from pygardenia.wrappers.io.output cimport Output
from pygardenia.wrappers.datetime_f cimport Datetime_f
cimport pygardenia.wrappers.io.output_control as wrapper


cdef class OutputControl(_BaseWrapperClass):
    __slots__ = (
        "dates", "crit_gw", "crit_riv",
        "crit_opti_gw", "crit_opti_riv",
        "riverflow", "watertable"
    )
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.output_control_alloc(&self._ptr)

    def __dealloc__(self):
        if self._alloc:
            wrapper.output_control_dealloc(&self._ptr)
    
    @staticmethod
    cdef OutputControl _no_alloc():
        cdef OutputControl wrapper = OutputControl.__new__(OutputControl, _alloc=False)
        return wrapper

    @property
    def dates(self):
        cdef int arr_size
        cdef bint alloc
        wrapper.output_control_get_dates_size(&self._ptr, &arr_size, &alloc)
        cdef ndarray arr = np.empty((arr_size,), dtype=object)
        cdef void **ptr1 = <void **> malloc(arr_size * sizeof(void *))
        if not ptr1:
            raise Exception("malloc failed!")
        if alloc:
            wrapper.output_control_get_dates(&self._ptr, ptr1, &arr_size)
            for i in range(arr_size):
                t1 = Datetime_f._no_alloc()
                t1._ptr = ptr1[i]
                arr[i] = t1.getDatetime()
        free(ptr1)
        cdef ndarray arr1 = np.reshape(arr, (arr_size))
        return arr1
    
    @property
    def crit_gw(self):
        cdef int arr_size
        cdef bint alloc
        wrapper.output_control_get_crit_gw_size(&self._ptr, &arr_size, &alloc)
        cdef ndarray arr = np.empty((arr_size,), dtype=object, order='F')
        cdef void **ptr1 = <void **> malloc(arr_size * sizeof(void *))
        if not ptr1:
            raise Exception("malloc failed!")
        if alloc:
            wrapper.output_control_get_crit_gw(&self._ptr, ptr1, &arr_size)
            for i in range(arr_size):
                t1 = CriteriaGroundwater._no_alloc()
                t1._ptr = ptr1[i]
                arr[i] = t1
        free(ptr1)
        cdef ndarray arr1 = np.reshape(arr, (arr_size))
        return arr1

    @property
    def crit_riv(self):
        cdef int arr_size
        cdef bint alloc
        wrapper.output_control_get_crit_riv_size(&self._ptr, &arr_size, &alloc)
        cdef void **ptr1 = <void **> malloc(arr_size * sizeof(void *))
        if not ptr1:
            raise Exception("malloc failed!")
        cdef ndarray arr = np.empty((arr_size,), dtype=object, order='F')
        if alloc:
            wrapper.output_control_get_crit_riv(&self._ptr, ptr1, &arr_size)
            for i in range(arr_size):
                t1 = CriteriaRiverflow._no_alloc()
                t1._ptr = ptr1[i]
                arr[i] = t1
        free(ptr1)
        cdef ndarray arr1 = np.reshape(arr, (arr_size))
        return arr1

    @property
    def crit_opti_gw(self):
        cdef int arr_size
        cdef bint alloc
        wrapper.output_control_get_crit_opti_gw_size(&self._ptr, &arr_size, &alloc)
        cdef ndarray arr = np.empty((arr_size,), dtype=object, order='F')
        cdef void **ptr1 = <void **> malloc(arr_size * sizeof(void *))
        if not ptr1:
            raise Exception("malloc failed!")
        if alloc:
            wrapper.output_control_get_crit_opti_gw(&self._ptr, ptr1, &arr_size)
            for i in range(arr_size):
                t1 = CriteriaGroundwater._no_alloc()
                t1._ptr = ptr1[i]
                arr[i] = t1
        free(ptr1)
        cdef ndarray arr1 = np.reshape(arr, (arr_size))
        return arr1

    @property
    def crit_opti_riv(self):
        cdef int arr_size
        cdef bint alloc
        wrapper.output_control_get_crit_opti_riv_size(&self._ptr, &arr_size, &alloc)
        cdef void **ptr1 = <void **> malloc(arr_size * sizeof(void *))
        if not ptr1:
            raise Exception("malloc failed!")
        cdef ndarray arr = np.empty((arr_size,), dtype=object, order='F')
        if alloc:
            wrapper.output_control_get_crit_opti_riv(&self._ptr, ptr1, &arr_size)
            for i in range(arr_size):
                t1 = CriteriaRiverflow._no_alloc()
                t1._ptr = ptr1[i]
                arr[i] = t1
        free(ptr1)
        cdef ndarray arr1 = np.reshape(arr, (arr_size))
        return arr1

    @property
    def riverflow(self):
        var = Output._no_alloc()
        wrapper.output_control_get_riverflow(&self._ptr, &var._ptr)
        return var

    @property
    def watertable(self):
        var = Output._no_alloc()
        wrapper.output_control_get_watertable(&self._ptr, &var._ptr)
        return var