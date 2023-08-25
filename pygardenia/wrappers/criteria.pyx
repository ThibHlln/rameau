cdef class CriteriaGroundwater:
    def __cinit__(self, bint alloc = True):
        if alloc:
            criteria_groundwater_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False

    def __dealloc__(self):
        if self._destroy:
            criteria_groundwater_dealloc(&self._ptr)
    
    @property
    def nash(self):
        cdef float var
        criteria_groundwater_get_nash(&self._ptr, &var)
        return var
    
    @nash.setter
    def nash(self, float var):
        criteria_groundwater_set_nash(&self._ptr, &var)


cdef class CriteriaRiverflow:
    def __cinit__(self, bint alloc = True):
        if alloc:
            criteria_riverflow_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False

    def __dealloc__(self):
        if self._destroy:
            criteria_riverflow_dealloc(&self._ptr)
    
    @property
    def nash(self):
        cdef float var
        criteria_riverflow_get_nash(&self._ptr, &var)
        return var

    @nash.setter
    def nash(self, float var):
        criteria_riverflow_set_nash(&self._ptr, &var)

    @property
    def kge(self):
        cdef float var
        criteria_riverflow_get_kge(&self._ptr, &var)
        return var

    @kge.setter
    def kge(self, float var):
        criteria_riverflow_set_kge(&self._ptr, &var)

    @property
    def kge_2012(self):
        cdef float var
        criteria_riverflow_get_kge_2012(&self._ptr, &var)
        return var

    @kge_2012.setter
    def kge_2012(self, float var):
        criteria_riverflow_set_kge_2012(&self._ptr, &var)

    @property
    def nash_sqrt(self):
        cdef float var
        criteria_riverflow_get_nash_sqrt(&self._ptr, &var)
        return var

    @nash_sqrt.setter
    def nash_sqrt(self, float var):
        criteria_riverflow_set_nash_sqrt(&self._ptr, &var)

    @property
    def kge_sqrt(self):
        cdef float var
        criteria_riverflow_get_kge_sqrt(&self._ptr, &var)
        return var

    @kge_sqrt.setter
    def kge_sqrt(self, float var):
        criteria_riverflow_set_kge_sqrt(&self._ptr, &var)

    @property
    def kge_2012_sqrt(self):
        cdef float var
        criteria_riverflow_get_kge_2012_sqrt(&self._ptr, &var)
        return var

    @kge_2012_sqrt.setter
    def kge_2012_sqrt(self, float var):
        criteria_riverflow_set_kge_2012_sqrt(&self._ptr, &var)

    @property
    def ratio(self):
        cdef float var
        criteria_riverflow_get_ratio(&self._ptr, &var)
        return var

    @ratio.setter
    def ratio(self, float var):
        criteria_riverflow_set_ratio(&self._ptr, &var)