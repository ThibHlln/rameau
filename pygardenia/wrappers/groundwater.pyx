from pygardenia.wrappers.parameter cimport Parameter
from pygardenia.wrappers.gw_res cimport GroundwaterReservoir
from pygardenia.wrappers.storage cimport Storage
import pygardenia as pg
from pygardenia.wrappers.utils import (
    convert_cytopy_param,
    convert_cytopy_gw_res,
    convert_cytopy_storage,
)
from numpy cimport ndarray, float32_t, int32_t
cimport numpy as np
import numpy as np
from libc.stdlib cimport malloc, free

cdef class Groundwater:
    def __cinit__(self, bint alloc = True, **kwargs):
        if alloc:
            gw_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False
    
    def __dealloc__(self):
        if self._destroy:
            gw_dealloc(&self._ptr)

    @property
    def weight(self):
        cdef float var
        gw_get_weight(&self._ptr, &var)
        return var

    @weight.setter
    def weight(self, float var):
        gw_set_weight(&self._ptr, &var)
    
    @property
    def baselevel(self):
        var = Parameter(alloc=False)
        gw_get_baselevel(&self._ptr, &var._ptr)
        return convert_cytopy_param(var)

    @baselevel.setter
    def baselevel(self, Parameter var):
        gw_set_baselevel(&self._ptr, &var._ptr)

    @property
    def watertable(self):
        var = Parameter(alloc=False)
        gw_get_watertable(&self._ptr, &var._ptr)
        return convert_cytopy_param(var)

    @watertable.setter
    def watertable(self, Parameter var):
        gw_set_watertable(&self._ptr, &var._ptr)

    @property
    def storage(self):
        var = Storage(alloc=False)
        gw_get_storage(&self._ptr, &var._ptr)
        return convert_cytopy_storage(var)

    @storage.setter
    def storage(self, Storage var):
        gw_set_storage(&self._ptr, &var._ptr)

    @property
    def reservoir(self):
        cdef int d
        cdef bint alloc
        gw_get_reservoir_size(&self._ptr, &d, &alloc)
        cdef ndarray var = np.empty((d, ), dtype=object)
        cdef void **ptr1 = <void **> malloc(d * sizeof(void *))
        if not ptr1:
            raise Exception("Malloc failed.")
        if alloc:
            gw_get_reservoir(&self._ptr, ptr1, &d)
            for i in range(d):
                var1 = GroundwaterReservoir(alloc=False)
                var1._ptr = ptr1[i]
                var[i] = convert_cytopy_gw_res(var1)
        free(ptr1)
        return np.array(var)

    @reservoir.setter
    def reservoir(self, ndarray[object, ndim=1] var):
        cdef int d
        d = var.shape[0]
        cdef void **ptr1 = <void **> malloc(d* sizeof(void *))
        cdef GroundwaterReservoir tmp
        for i in range(d):
            tmp = var[i]
            ptr1[i] = tmp._ptr
        gw_set_reservoir(&self._ptr, ptr1, &d)
        free(ptr1)