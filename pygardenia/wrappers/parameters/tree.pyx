import numpy as np
cimport numpy as np
from numpy cimport ndarray
from libc.stdlib cimport malloc, free

import pygardenia as pg

from pygardenia.wrappers._base_wrapper_class cimport BaseWrapperClass
from pygardenia.wrappers.parameters.basin cimport Basin
cimport pygardenia.wrappers.parameters.tree as wrapper
cimport pygardenia.wrappers.mod_main as mod_main
from pygardenia.wrappers.records.serde_error cimport ErrorType

cdef class Tree(BaseWrapperClass):
    __slots__ = ("basins", "nbasin", "nconfl", "ngw_reservoir")
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.tree_alloc(&self._ptr)

    def __dealloc__(self):
        if self._alloc:
            wrapper.tree_dealloc(&self._ptr)

    def __init__(self, basins=None, connection=None):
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
                basins[i]._ibasin = i + 1
                basins[i].id_basin = i + 1
                basins[i].id_downstream = connection[i + 1]
            self.basins = np.array(basins)
        elif isinstance(basins, np.ndarray):
            if basins.size == 0:
                raise ValueError("Empty numpy.ndarray not allowed!")
            for i, res in enumerate(basins):
                if isinstance(res, dict):
                    basins[i] = Basin(**res)
                basins[i]._ibasin = i + 1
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
                value._ibasin = i + 1
                value.id_basin = key
                value.id_downstream = connection[key]
                values.append(value)
            self.basins = np.array(values)
        else:
            raise TypeError(f"Type {type(basins)} not allowed.")
        
        self.nbasin = len(self.basins)
        self._set_nconfl()
        self._set_strahler_order()
        self._set_ngw_reservoir()
        self._set_meteo()
    
    @staticmethod
    def from_csv(path, basins=None):
        cdef Tree tree = Tree.__new__(Tree)
        cdef int len1 = len(path)
        if basins is None:
            raise ValueError("basins keyword is required.")
        if isinstance(basins, list):
            if not bool(basins):
                raise ValueError("Empty list not allowed!")
            for i, res in enumerate(basins):
                if isinstance(res, dict):
                    basins[i] = Basin(**res)
            tree.basins = np.array(basins)
        elif isinstance(basins, np.ndarray):
            if basins.size == 0:
                raise ValueError("Empty numpy.ndarray not allowed!")
            for i, res in enumerate(basins):
                if isinstance(res, dict):
                    basins[i] = Basin(**res)
            tree.basins = basins
        elif isinstance(basins, dict):
            if not basins.keys():
                raise ValueError("Empty dict not allowed!")
            values = []
            for i, (key, value) in enumerate(basins.items()):
                if isinstance(value, dict):
                    value = Basin(**value)
                if key <= 0:
                    raise ValueError("Basin id needs to be greater than 0!")
                values.append(value)
            tree.basins = np.array(values)
        else:
            raise TypeError(f"Type {type(basins)} not allowed.")
        tree.nbasin = len(basins)
        wrapper.tree_read_tree_from_file(
            &tree._ptr, path.encode('utf-8'), &len1
        )
        error = ErrorType._no_alloc()
        mod_main.mod_main_get_error(&error._ptr)
        if error.stat != 0:
            raise RuntimeError(error.message.decode("utf-8"))
        tree._set_nconfl()
        tree._set_strahler_order()
        tree._set_ngw_reservoir()
        tree._set_meteo()
        return tree
    
    def to_csv(self, path):
        header = "Basin Upstream Confluence Name\n"
        with open(path, 'w') as f:
            f.write(header)
            for i, basin in enumerate(self.basins):
                line = ' '.join(
                    [
                        str(basin.id_basin),
                        str(basin.id_downstream),
                        str(int(basin.is_confluence)),
                        '"' + basin.name + '"'
                    ]
                )
                f.write(line)
                if i != len(self.basins) - 1:
                    f.write('\n')

    @staticmethod
    cdef Tree _no_alloc():
        cdef Tree wrapper = Tree.__new__(Tree, _alloc=False)
        return wrapper
    
    @property
    def nbasin(self):
        cdef int val
        wrapper.tree_get_nbasin(&self._ptr, &val)
        return val

    @nbasin.setter
    def nbasin(self, int var):
        wrapper.tree_set_nbasin(&self._ptr, &var)

    @property
    def nconfl(self):
        cdef int val
        wrapper.tree_get_nconfl(&self._ptr, &val)
        return val

    @nconfl.setter
    def nconfl(self, int var):
        wrapper.tree_set_nconfl(&self._ptr, &var)

    @property
    def ngw_reservoir(self):
        cdef int val
        wrapper.tree_get_ngw_reservoir(&self._ptr, &val)
        return val

    @ngw_reservoir.setter
    def ngw_reservoir(self, int var):
        wrapper.tree_set_ngw_reservoir(&self._ptr, &var)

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
                var1 = Basin._no_alloc()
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
        if d > 0:
            for i in range(d):
                tmp = var[i]
                ptr1[i] = tmp._ptr
            wrapper.tree_set_basins(&self._ptr, ptr1, &d)
        free(ptr1)
    
    def _set_nconfl(self):
        wrapper.tree_sub_set_nconfl(&self._ptr)
    
    def _set_ngw_reservoir(self):
        wrapper.tree_sub_set_ngw_reservoir(&self._ptr)
    
    def _set_strahler_order(self):
        wrapper.tree_sub_set_strahler_order(&self._ptr)

    def _set_meteo(self):
        wrapper.tree_sub_set_meteo(&self._ptr)