from pygardenia.wrappers.parameter cimport Parameter
from pygardenia.wrappers.gw_res cimport GroundwaterReservoir
from pygardenia.wrappers.storage cimport Storage
import pygardenia as pg
from pygardenia.wrappers.utils import _check_kwargs, _construct_type
cimport pygardenia.wrappers.groundwater as wrapper
from numpy cimport ndarray
import numpy as np
from libc.stdlib cimport malloc, free

cdef class Groundwater:
    def __cinit__(self, **kwargs):
        alloc = kwargs.get("alloc", True)
        if alloc:
            wrapper.gw_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False
    
    def __dealloc__(self):
        if self._destroy:
            wrapper.gw_dealloc(&self._ptr)

    def __init__(
            self,
            reservoir: list[GroundwaterReservoir | dict] |
                np.ndarray[GroundwaterReservoir | dict] = None,
            weight : int | float = None,
            baselevel: dict | Parameter = None,
            watertable: int |float = None,
            storage: dict | Storage = None,
            **kwargs
        ):

        _check_kwargs(
            kwargs,
            ["reservoir", "weight", "baselevel", "watertable", "storage"]
        )

        alloc = kwargs.get("alloc", True)
        if alloc:
            if baselevel is not None:
                self.baselevel = _construct_type(baselevel, Parameter)
            if storage is not None:
                self.storage = _construct_type(storage, Storage)
            if watertable is not None:
                self.watertable = int(watertable)

            if isinstance(weight, (int, float)):
                self.weight = float(weight)
        
            if isinstance(reservoir, list):
                if not bool(reservoir):
                    raise ValueError("Empty list not allowed!")
                for i, res in enumerate(reservoir):
                    if isinstance(res, dict):
                        reservoir[i] = GroundwaterReservoir(**res)
                self.reservoir = np.array(reservoir)
            elif isinstance(reservoir, np.ndarray):
                if reservoir.size == 0:
                    raise ValueError("Empty numpy.ndarray not allowed!")
                for i, res in enumerate(reservoir):
                    if isinstance(res, dict):
                        reservoir[i] = GroundwaterReservoir(**res)
                self.reservoir = reservoir
            else:
                self.reservoir = np.array([GroundwaterReservoir()])
        
            if self.watertable > len(reservoir) or self.watertable <= 0:
                raise ValueError("Inconsistent value of watertable reservoir")

    @property
    def weight(self):
        cdef float var
        wrapper.gw_get_weight(&self._ptr, &var)
        return var

    @weight.setter
    def weight(self, float var):
        wrapper.gw_set_weight(&self._ptr, &var)
    
    @property
    def baselevel(self):
        var = Parameter(alloc=False)
        wrapper.gw_get_baselevel(&self._ptr, &var._ptr)
        return var

    @baselevel.setter
    def baselevel(self, Parameter var):
        wrapper.gw_set_baselevel(&self._ptr, &var._ptr)

    @property
    def watertable(self):
        cdef int var
        wrapper.gw_get_watertable(&self._ptr, &var)
        return var

    @watertable.setter
    def watertable(self, int var):
        wrapper.gw_set_watertable(&self._ptr, &var)

    @property
    def storage(self):
        var = Storage(alloc=False)
        wrapper.gw_get_storage(&self._ptr, &var._ptr)
        return var

    @storage.setter
    def storage(self, Storage var):
        wrapper.gw_set_storage(&self._ptr, &var._ptr)

    @property
    def reservoir(self):
        cdef int d
        cdef bint alloc
        wrapper.gw_get_reservoir_size(&self._ptr, &d, &alloc)
        cdef ndarray var = np.empty((d, ), dtype=object)
        cdef void **ptr1 = <void **> malloc(d * sizeof(void *))
        if not ptr1:
            raise Exception("Malloc failed.")
        if alloc:
            wrapper.gw_get_reservoir(&self._ptr, ptr1, &d)
            for i in range(d):
                var1 = GroundwaterReservoir(alloc=False)
                var1._ptr = ptr1[i]
                var[i] = var1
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
        wrapper.gw_set_reservoir(&self._ptr, ptr1, &d)
        free(ptr1)