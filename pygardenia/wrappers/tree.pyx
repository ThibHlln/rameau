from pygardenia.wrappers.basin cimport Basin
import pygardenia as pg
from pygardenia.wrappers.utils import (
    convert_cytopy_basin,
)
from libc.stdlib cimport malloc, free
import numpy as np
cimport numpy as np
from numpy cimport ndarray

cdef class Tree:
    def __cinit__(self, bint alloc = True, **kwargs):
        if alloc:
            tree_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False
    
    def __dealloc__(self):
        if self._destroy:
            tree_dealloc(&self._ptr)
    
    @property
    def nbasin(self):
        cdef int val
        tree_get_nbasin(&self._ptr, &val)
        return val

    @nbasin.setter
    def nbasin(self, int var):
        tree_set_nbasin(&self._ptr, &var)

    @property
    def basins(self):
        cdef int d
        cdef bint alloc
        tree_get_basins_size(&self._ptr, &d, &alloc)
        cdef ndarray var = np.empty((d, ), dtype=object)
        cdef void **ptr1 = <void **> malloc(d * sizeof(void *))
        if not ptr1:
            raise Exception("Malloc failed.")
        if alloc:
            tree_get_basins(&self._ptr, ptr1, &d)
            for i in range(d):
                var1 = Basin(alloc=False)
                var1._ptr = ptr1[i]
                var[i] = convert_cytopy_basin(var1)
        free(ptr1)
        return np.array(var)

    @basins.setter
    def basins(self, ndarray[object, ndim=1] var):
        cdef int d
        d = var.shape[0]
        cdef void **ptr1 = <void **> malloc(d* sizeof(void *))
        cdef Basin tmp
        for i in range(d):
            tmp = var[i]
            ptr1[i] = tmp._ptr
        tree_set_basins(&self._ptr, ptr1, &d)
        free(ptr1)
    
    def set_nconfl(self):
        tree_sub_set_nconfl(&self._ptr)
    
    def set_ngw_reservoir(self):
        tree_sub_set_ngw_reservoir(&self._ptr)
    
    def set_strahler_order(self):
        tree_sub_set_strahler_order(&self._ptr)

    def set_meteo(self):
        tree_sub_set_meteo(&self._ptr)