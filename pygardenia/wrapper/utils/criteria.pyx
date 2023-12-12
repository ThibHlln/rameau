from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
cimport pygardenia.wrappers.utils.criteria as wrapper

cdef class CriteriaGroundwater(_BaseWrapperClass):
    __slots__ = ("nse",)
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.criteria_groundwater_alloc(&self._ptr)

    def __dealloc__(self):
        if self._alloc:
            wrapper.criteria_groundwater_dealloc(&self._ptr)

    @staticmethod
    cdef CriteriaGroundwater _no_alloc():
        cdef CriteriaGroundwater wrapper = CriteriaGroundwater.__new__(CriteriaGroundwater, _alloc=False)
        return wrapper
    
    @property
    def nse(self):
        cdef float var
        wrapper.criteria_groundwater_get_nse(&self._ptr, &var)
        return var
    
    @nse.setter
    def nse(self, float var):
        wrapper.criteria_groundwater_set_nse(&self._ptr, &var)


cdef class CriteriaRiverflow(_BaseWrapperClass):
    __slots__ = (
        "nse", "kge", "kge_2012",
        "nse_sqrt", "kge_sqrt", "kge_2012_sqrt",
        "nse_log", "kge_log", "kge_2012_log",
        "ratio"
    )
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.criteria_riverflow_alloc(&self._ptr)

    def __dealloc__(self):
        if self._alloc:
            wrapper.criteria_riverflow_dealloc(&self._ptr)

    @staticmethod
    cdef CriteriaRiverflow _no_alloc():
        cdef CriteriaRiverflow wrapper = CriteriaRiverflow.__new__(CriteriaRiverflow, _alloc=False)
        return wrapper
    
    @property
    def nse(self):
        cdef float var
        wrapper.criteria_riverflow_get_nse(&self._ptr, &var)
        return var

    @nse.setter
    def nse(self, float var):
        wrapper.criteria_riverflow_set_nse(&self._ptr, &var)

    @property
    def kge(self):
        cdef float var
        wrapper.criteria_riverflow_get_kge(&self._ptr, &var)
        return var

    @kge.setter
    def kge(self, float var):
        wrapper.criteria_riverflow_set_kge(&self._ptr, &var)

    @property
    def kge_2012(self):
        cdef float var
        wrapper.criteria_riverflow_get_kge_2012(&self._ptr, &var)
        return var

    @kge_2012.setter
    def kge_2012(self, float var):
        wrapper.criteria_riverflow_set_kge_2012(&self._ptr, &var)

    @property
    def nse_sqrt(self):
        cdef float var
        wrapper.criteria_riverflow_get_nse_sqrt(&self._ptr, &var)
        return var

    @nse_sqrt.setter
    def nse_sqrt(self, float var):
        wrapper.criteria_riverflow_set_nse_sqrt(&self._ptr, &var)

    @property
    def kge_sqrt(self):
        cdef float var
        wrapper.criteria_riverflow_get_kge_sqrt(&self._ptr, &var)
        return var

    @kge_sqrt.setter
    def kge_sqrt(self, float var):
        wrapper.criteria_riverflow_set_kge_sqrt(&self._ptr, &var)

    @property
    def kge_2012_sqrt(self):
        cdef float var
        wrapper.criteria_riverflow_get_kge_2012_sqrt(&self._ptr, &var)
        return var

    @kge_2012_sqrt.setter
    def kge_2012_sqrt(self, float var):
        wrapper.criteria_riverflow_set_kge_2012_sqrt(&self._ptr, &var)

    @property
    def nse_log(self):
        cdef float var
        wrapper.criteria_riverflow_get_nse_log(&self._ptr, &var)
        return var

    @nse_log.setter
    def nse_log(self, float var):
        wrapper.criteria_riverflow_set_nse_log(&self._ptr, &var)

    @property
    def kge_log(self):
        cdef float var
        wrapper.criteria_riverflow_get_kge_log(&self._ptr, &var)
        return var

    @kge_log.setter
    def kge_log(self, float var):
        wrapper.criteria_riverflow_set_kge_log(&self._ptr, &var)

    @property
    def kge_2012_log(self):
        cdef float var
        wrapper.criteria_riverflow_get_kge_2012_log(&self._ptr, &var)
        return var

    @kge_2012_log.setter
    def kge_2012_log(self, float var):
        wrapper.criteria_riverflow_set_kge_2012_log(&self._ptr, &var)

    @property
    def ratio(self):
        cdef float var
        wrapper.criteria_riverflow_get_ratio(&self._ptr, &var)
        return var

    @ratio.setter
    def ratio(self, float var):
        wrapper.criteria_riverflow_set_ratio(&self._ptr, &var)