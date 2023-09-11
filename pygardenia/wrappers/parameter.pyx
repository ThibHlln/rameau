from pygardenia.wrappers.utils import _check_kwargs
cimport pygardenia.wrappers.parameter as cparameter

cdef class Parameter:
    def __cinit__(self, **kwargs):
        alloc = kwargs.get("alloc", True)
        if alloc:
            cparameter.parameter_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False
    
    def __dealloc__(self):
        if self._destroy:
            cparameter.parameter_dealloc(&self._ptr)

    def __init__(
            self,
            value: int | float = None,
            min: int | float  = None,
            max: int | float  = None,
            opti: int | float  = None,
            sameas: int | float  = None,
            **kwargs
        ):

        _check_kwargs(
            kwargs,
            ["alloc", "value", "min", "max", "opti", "sameas"]
        )

        if value is not None:
            self.value = float(value)
        if min is not None:
            self.min = float(min)
        if max is not None:
            self.max = float(max)
        if opti is not None:
            self.opti = int(opti)
        if sameas is not None:
            self.sameas = int(sameas)

    def to_dict(self):
        return {
            "value":self.value,
            "min":self.min,
            "max":self.max,
            "opti":self.opti,
            "saemas":self.sameas
        }
    
    @property
    def value(self):
        cdef float var
        cparameter.parameter_get_value(&self._ptr, &var)
        return var
    
    @value.setter
    def value(self, float var):
        cparameter.parameter_set_value(&self._ptr, &var)

    @property
    def min(self):
        cdef float var
        cparameter.parameter_get_min(&self._ptr, &var)
        return var
    
    @min.setter
    def min(self, float var):
        cparameter.parameter_set_min(&self._ptr, &var)

    @property
    def max(self):
        cdef float var
        cparameter.parameter_get_max(&self._ptr, &var)
        return var
    
    @max.setter
    def max(self, float var):
        cparameter.parameter_set_max(&self._ptr, &var)

    @property
    def opti(self):
        cdef int var
        cparameter.parameter_get_opti(&self._ptr, &var)
        return var
    
    @opti.setter
    def opti(self, int var):
        cparameter.parameter_set_opti(&self._ptr, &var)

    @property
    def sameas(self):
        cdef int var
        cparameter.parameter_get_sameas(&self._ptr, &var)
        return var
    
    @sameas.setter
    def sameas(self, int var):
        cparameter.parameter_set_sameas(&self._ptr, &var)