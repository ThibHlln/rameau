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
    
    property nash:
        def __get__(self):
            cdef float var
            criteria_groundwater_get_nash(&self._ptr, &var)
            return var

        def __set__(self, float var):
            criteria_groundwater_get_nash(&self._ptr, &var)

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
    
    property nash:
        def __get__(self):
            cdef float var
            criteria_riverflow_get_nash(&self._ptr, &var)
            return var

        def __set__(self, float var):
            criteria_riverflow_get_nash(&self._ptr, &var)

    property kge:
        def __get__(self):
            cdef float var
            criteria_riverflow_get_kge(&self._ptr, &var)
            return var

        def __set__(self, float var):
            criteria_riverflow_get_kge(&self._ptr, &var)

    property kge_2012:
        def __get__(self):
            cdef float var
            criteria_riverflow_get_kge_2012(&self._ptr, &var)
            return var

        def __set__(self, float var):
            criteria_riverflow_get_kge_2012(&self._ptr, &var)

    property nash_sqrt:
        def __get__(self):
            cdef float var
            criteria_riverflow_get_nash_sqrt(&self._ptr, &var)
            return var

        def __set__(self, float var):
            criteria_riverflow_get_nash_sqrt(&self._ptr, &var)

    property kge_sqrt:
        def __get__(self):
            cdef float var
            criteria_riverflow_get_kge_sqrt(&self._ptr, &var)
            return var

        def __set__(self, float var):
            criteria_riverflow_get_kge_sqrt(&self._ptr, &var)

    property kge_2012_sqrt:
        def __get__(self):
            cdef float var
            criteria_riverflow_get_kge_2012_sqrt(&self._ptr, &var)
            return var

        def __set__(self, float var):
            criteria_riverflow_get_kge_2012_sqrt(&self._ptr, &var)

    property ratio:
        def __get__(self):
            cdef float var
            criteria_riverflow_get_ratio(&self._ptr, &var)
            return var

        def __set__(self, float var):
            criteria_riverflow_get_ratio(&self._ptr, &var)