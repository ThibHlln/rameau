from numpy cimport ndarray
import numpy as np
cimport numpy as np
from libc.stdlib cimport malloc, free

from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
from pygardenia.wrappers.parameters.parameter cimport Parameter
from pygardenia.wrappers.parameters.groundwater.groundwater_reservoir cimport GroundwaterReservoir
from pygardenia.wrappers.parameters.groundwater.storage cimport Storage
cimport pygardenia.wrappers.parameters.groundwater.groundwater as wrapper
from pygardenia.wrappers._utils import _build_type, _check_scalar

cdef class Groundwater(_BaseWrapperClass):
    __slots__ = (
        "reservoir", "weight", "baselevel",
        "watertable", "storage", "obslim"
    )
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.gw_alloc(&self._ptr)
    
    def __dealloc__(self):
        if self._alloc:
            wrapper.gw_dealloc(&self._ptr)

    def __init__(
            self,
            reservoir=np.array([GroundwaterReservoir()]),
            weight=0,
            baselevel=None,
            watertable=1,
            storage=None,
            obslim=[0.0, 0.0]
        ):
        if baselevel is not None:
            self.baselevel = _build_type(baselevel, Parameter)
        if storage is not None:
            self.storage = _build_type(storage, Storage)
        if watertable is not None:
            self.watertable = int(watertable)

        _check_scalar(weight)
        self.weight = float(weight)

        if isinstance(obslim, (list, tuple)):
            obslim = np.array(obslim).astype(np.float32)
        elif isinstance(obslim, np.ndarray):
            obslim = obslim.astype(np.float32)
        else:
            raise TypeError("Error in reading obslim")
        self.obslim = obslim
        
        tmp = []
        if isinstance(reservoir, list):
            if not bool(reservoir):
                raise ValueError("Empty list not allowed!")
            for res in reservoir:
                if isinstance(res, dict):
                    tmp.append(GroundwaterReservoir(**res))
                else:
                    tmp.append(res)
            self.reservoir = np.array(tmp)
        elif isinstance(reservoir, np.ndarray):
            if reservoir.size == 0:
                raise ValueError("Empty numpy.ndarray not allowed!")
            for res in reservoir:
                if isinstance(res, dict):
                    tmp.append(GroundwaterReservoir(**res))
                else:
                    tmp.append(res)
            self.reservoir = np.array(tmp)
        else:
            raise TypeError(f"Type {type(reservoir)} not allowed.")
        
        if self.watertable > len(reservoir) or self.watertable <= 0:
            raise ValueError("Inconsistent value of watertable reservoir")

    @staticmethod
    cdef Groundwater _no_alloc():
        cdef Groundwater wrapper = Groundwater.__new__(Groundwater, _alloc=False)
        return wrapper
    
    @property
    def weight(self):
        cdef float var
        wrapper.gw_get_weight(&self._ptr, &var)
        return round(var, 2)

    @weight.setter
    def weight(self, float var):
        wrapper.gw_set_weight(&self._ptr, &var)
    
    @property
    def baselevel(self):
        var = Parameter._no_alloc()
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
        var = Storage._no_alloc()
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
        cdef ndarray var = np.empty((d, ), dtype=object, order='F')
        cdef void **ptr1 = <void **> malloc(d * sizeof(void *))
        if not ptr1:
            raise Exception("Malloc failed.")
        if alloc:
            wrapper.gw_get_reservoir(&self._ptr, ptr1, &d)
            for i in range(d):
                var1 = GroundwaterReservoir._no_alloc()
                var1._ptr = ptr1[i]
                var[i] = var1
        free(ptr1)
        return np.array(var)

    @reservoir.setter
    def reservoir(self, ndarray[object, ndim=1] var):
        var = np.asfortranarray(var)
        cdef int d
        d = var.shape[0]
        cdef void **ptr1 = <void **> malloc(d* sizeof(void *))
        cdef GroundwaterReservoir tmp
        if d > 0:
            for i in range(d):
                tmp = var[i]
                ptr1[i] = tmp._ptr
            wrapper.gw_set_reservoir(&self._ptr, ptr1, &d)
        free(ptr1)

    @property
    def obslim(self):
        cdef ndarray var = np.empty((2, ), dtype=np.float32)
        wrapper.gw_get_obslim(&self._ptr, <float *> var.data)
        return var

    @obslim.setter
    def obslim(self, ndarray[float, ndim=1] var):
        if len(var) == 2:
            wrapper.gw_set_obslim(&self._ptr, <float *> var.data)
        else:
            raise TypeError(f"Size should be 2")