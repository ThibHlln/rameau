from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
cimport pygardenia.wrappers.parameters.parameter as cparameter
from pygardenia.wrappers._utils import _check_bool

cdef class Parameter(_BaseWrapperClass):
    __slots__ = ("value", "opti", "lower", "upper")
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            cparameter.parameter_alloc(&self._ptr)
    
    def __dealloc__(self):
        if self._alloc:
            cparameter.parameter_dealloc(&self._ptr)

    def __init__(self, value=0, opti=False, lower=0, upper=0, sameas=0):
        self.value = value
        _check_bool(opti)
        self.opti = opti
        self.lower = lower
        self.upper = upper
        self.sameas = sameas


    def __eq__(self, Parameter other):
        return (
            self.value == other.value and
            self.opti == other.opti and
            self.lower == other.lower and
            self.upper == other.upper and
            self.sameas == other.sameas
        )
    
    
    def __eq__(self, Parameter other):
        return (
            self.value == other.value and
            self.opti == other.opti and
            self.lower == other.lower and
            self.upper == other.upper and
            self.sameas == other.sameas
        )
    
    @staticmethod
    cdef Parameter _no_alloc():
        cdef Parameter wrapper = Parameter.__new__(Parameter, _alloc=False)
        return wrapper
    
    @property
    def value(self):
        cdef float var
        cparameter.parameter_get_value(&self._ptr, &var)
        return var
    
    @value.setter
    def value(self, float var):
        cparameter.parameter_set_value(&self._ptr, &var)

    @property
    def lower(self):
        cdef float var
        cparameter.parameter_get_lower(&self._ptr, &var)
        return var
    
    @lower.setter
    def lower(self, float var):
        cparameter.parameter_set_lower(&self._ptr, &var)

    @property
    def upper(self):
        cdef float var
        cparameter.parameter_get_upper(&self._ptr, &var)
        return var
    
    @upper.setter
    def upper(self, float var):
        cparameter.parameter_set_upper(&self._ptr, &var)

    @property
    def opti(self):
        cdef bint var
        cparameter.parameter_get_opti(&self._ptr, &var)
        return var
    
    @opti.setter
    def opti(self, bint var):
        cparameter.parameter_set_opti(&self._ptr, &var)

    @property
    def sameas(self):
        cdef int var
        cparameter.parameter_get_sameas(&self._ptr, &var)
        return var
    
    @sameas.setter
    def sameas(self, int var):
        cparameter.parameter_set_sameas(&self._ptr, &var)