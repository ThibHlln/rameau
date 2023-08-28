cdef class Parameter:
    def __cinit__(self, bint alloc=True, *args, **kwargs):
        if alloc:
            parameter_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False

    def __dealloc__(self):
        if self._destroy:
            parameter_dealloc(&self._ptr)
    
    @property
    def value(self):
        cdef float var
        parameter_get_value(&self._ptr, &var)
        return var
    
    @value.setter
    def value(self, float var):
        parameter_set_value(&self._ptr, &var)

    @property
    def min(self):
        cdef float var
        parameter_get_min(&self._ptr, &var)
        return var
    
    @min.setter
    def min(self, float var):
        parameter_set_min(&self._ptr, &var)

    @property
    def max(self):
        cdef float var
        parameter_get_max(&self._ptr, &var)
        return var
    
    @max.setter
    def max(self, float var):
        parameter_set_max(&self._ptr, &var)

    @property
    def opti(self):
        cdef int var
        parameter_get_opti(&self._ptr, &var)
        return var
    
    @opti.setter
    def opti(self, int var):
        parameter_set_opti(&self._ptr, &var)

    @property
    def sameas(self):
        cdef int var
        parameter_get_sameas(&self._ptr, &var)
        return var
    
    @sameas.setter
    def sameas(self, int var):
        parameter_set_sameas(&self._ptr, &var)