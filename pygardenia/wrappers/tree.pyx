from pygardenia.wrappers.basin cimport Basin
from pygardenia.wrappers.utils import _check_kwargs
cimport pygardenia.wrappers.tree as wrapper
from libc.stdlib cimport malloc, free
import numpy as np
from numpy cimport ndarray

cdef class Tree:
    def __cinit__(self,  **kwargs):
        alloc = kwargs.get("alloc", True)
        if alloc:
            wrapper.tree_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False

    def __init__(
            self,
            basins: list[Basin | dict] |
                np.ndarray[Basin | dict] |
                dict[int:[Basin | dict]] = None,
            connection: dict[int:int] = None,
            **kwargs
        ):

        _check_kwargs(
            kwargs,
            ["alloc", "basins", "connection"]
        )

        alloc = kwargs.get("alloc", True)
        if alloc:
            if basins is None:
                raise ValueError("basins keyword is required.")
            if len(basins) == 1 and connection is None:
                connection = {1:0}
            elif len(basins) > 1 and connection is None:
                raise ValueError("connection keyword required.")
        
            if len(connection) != len(basins):
                raise ValueError("Mismatched size between basins and connection.")
        
            if isinstance(basins, list):
                if not bool(basins):
                    raise ValueError("Empty list not allowed!")
                for i, res in enumerate(basins):
                    if isinstance(res, dict):
                        basins[i] = Basin(**res)
                    basins[i].ibasin = i + 1
                    basins[i].id_basin = i + 1
                    basins[i].id_downstream = connection[i + 1]
                self.basins = np.array(basins)
            elif isinstance(basins, np.ndarray):
                if basins.size == 0:
                    raise ValueError("Empty numpy.ndarray not allowed!")
                for i, res in enumerate(basins):
                    if isinstance(res, dict):
                        basins[i] = Basin(**res)
                    basins[i].ibasin = i + 1
                    basins[i].id_basin = i + 1
                    basins[i].id_downstream = connection[i + 1]
                self.basins = basins
            elif isinstance(basins, dict):
                if not basins.keys():
                    raise ValueError("Empty dict not allowed!")
                values = []
                for i, (key, value) in enumerate(basins.items()):
                    if isinstance(value, dict):
                        value = Basin(**value)
                    if key <= 0:
                        raise ValueError("Basin id needs to be greater than 0!")
                    value.ibasin = i + 1
                    value.id_basin = key
                    value.id_downstream = connection[key]
                    values.append(value)
                self.basins = np.array(values)
            else:
                raise ValueError("Input constructor not properly called!")
        
            self.nbasin = len(self.basins)
            self.set_nconfl()
            self.set_strahler_order()
            self.set_ngw_reservoir()
            self.set_meteo()

    def __dealloc__(self):
        if self._destroy:
            wrapper.tree_dealloc(&self._ptr)
    
    @property
    def nbasin(self):
        cdef int val
        wrapper.tree_get_nbasin(&self._ptr, &val)
        return val

    @nbasin.setter
    def nbasin(self, int var):
        wrapper.tree_set_nbasin(&self._ptr, &var)

    @property
    def basins(self):
        cdef int d
        cdef bint alloc
        wrapper.tree_get_basins_size(&self._ptr, &d, &alloc)
        cdef ndarray var = np.empty((d, ), dtype=object)
        cdef void **ptr1 = <void **> malloc(d * sizeof(void *))
        if not ptr1:
            raise Exception("Malloc failed.")
        if alloc:
            wrapper.tree_get_basins(&self._ptr, ptr1, &d)
            for i in range(d):
                var1 = Basin(alloc=False)
                var1._ptr = ptr1[i]
                var[i] = var1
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
        wrapper.tree_set_basins(&self._ptr, ptr1, &d)
        free(ptr1)
    
    def set_nconfl(self):
        wrapper.tree_sub_set_nconfl(&self._ptr)
    
    def set_ngw_reservoir(self):
        wrapper.tree_sub_set_ngw_reservoir(&self._ptr)
    
    def set_strahler_order(self):
        wrapper.tree_sub_set_strahler_order(&self._ptr)

    def set_meteo(self):
        wrapper.tree_sub_set_meteo(&self._ptr)