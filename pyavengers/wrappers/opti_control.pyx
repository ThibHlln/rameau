import numpy as np
from numpy cimport ndarray 
from libc.stdlib cimport malloc, free

from pyavengers.wrappers.criteria cimport CriteriaGroundwater, CriteriaRiverflow

cdef class OptiControl:
    def __cinit__(self, bint alloc = True):
        if alloc:
            opti_control_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False

    def __dealloc__(self):
        if self._destroy:
            opti_control_dealloc(&self._ptr)
    
    property crit_gw:
        def __get__(self):
            cdef void *ptr
            cdef int arr_size
            cdef bint alloc
            opti_control_get_crit_gw_size(&self._ptr, &arr_size, &alloc)
            cdef void **ptr1 = <void **> malloc(arr_size * sizeof(void *))
            if not ptr1:
                raise Exception("malloc failed!")
            cdef ndarray arr = np.empty((arr_size,), dtype=object, order='F')
            if alloc:
                opti_control_get_crit_gw(&self._ptr, ptr1, &arr_size)
                for i in range(arr_size):
                    t1 = CriteriaGroundwater(alloc=False)
                    t1._ptr = ptr1[i]
                    arr[i] = t1
                free(ptr1)
            cdef ndarray arr1 = np.reshape(arr, (arr_size), order="F")
            return arr1

        def __set__(self, ndarray[object, ndim=1] var_in):
            cdef int var_size = len(var_in)
            cdef ndarray var = np.asfortranarray(var_in)
            cdef ndarray var1 = np.reshape(var, (var_size), order="F")
            for i in range(var_size):
                if type(var1[i]) != CriteriaGroundwater:
                    raise TypeError("OptiControl has wrong type!")
            cdef void **ptr1 = <void **> malloc(var_size * sizeof(void *))
            if not ptr1:
                raise Exception("malloc failed!")
            cdef CriteriaGroundwater tmp
            for i in range(var_size):
                tmp = var1[i]
                ptr1[i] = tmp._ptr
            opti_control_set_crit_gw(&self._ptr, ptr1, &var_size)
            free(ptr1)

    property crit_riv:
        def __get__(self):
            cdef void *ptr
            cdef int arr_size
            cdef bint alloc
            opti_control_get_crit_riv_size(&self._ptr, &arr_size, &alloc)
            cdef void **ptr1 = <void **> malloc(arr_size * sizeof(void *))
            if not ptr1:
                raise Exception("malloc failed!")
            cdef ndarray arr = np.empty((arr_size,), dtype=object, order='F')
            if alloc:
                opti_control_get_crit_riv(&self._ptr, ptr1, &arr_size)
                for i in range(arr_size):
                    t1 = CriteriaRiverflow(alloc=False)
                    t1._ptr = ptr1[i]
                    arr[i] = t1
                free(ptr1)
            cdef ndarray arr1 = np.reshape(arr, (arr_size), order="F")
            return arr1

        def __set__(self, ndarray[object, ndim=1] var_in):
            cdef int var_size = len(var_in)
            cdef ndarray var = np.asfortranarray(var_in)
            cdef ndarray var1 = np.reshape(var, (var_size), order="F")
            for i in range(var_size):
                if type(var1[i]) != CriteriaRiverflow:
                    raise TypeError("OptiControl has wrong type!")
            cdef void **ptr1 = <void **> malloc(var_size * sizeof(void *))
            if not ptr1:
                raise Exception("malloc failed!")
            cdef CriteriaRiverflow tmp
            for i in range(var_size):
                tmp = var1[i]
                ptr1[i] = tmp._ptr
            opti_control_set_crit_riv(&self._ptr, ptr1, &var_size)
            free(ptr1)