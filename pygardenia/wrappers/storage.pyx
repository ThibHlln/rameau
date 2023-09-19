from pygardenia.wrappers.parameter cimport Parameter
cimport pygardenia.wrappers.storage as wrapper
from pygardenia.wrappers._utils import _construct_type, _check_bool

cdef class Storage:
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.storage_alloc(&self._ptr)
    
    def __dealloc__(self):
        if self._alloc:
            wrapper.storage_dealloc(&self._ptr)

    def __init__(self, coefficient=None, regression=True):
        if coefficient is not None:
            self.coefficient = _construct_type(coefficient, Parameter)

        _check_bool(regression)
        self.regression = regression
    
    def __eq__(self, Storage other):
        return (
            self.regression == other.regression and
            self.coefficient == other.coefficient
        )

    @staticmethod
    cdef Storage _no_alloc():
        cdef Storage wrapper = Storage.__new__(Storage, _alloc=False)
        return wrapper

    @property
    def regression(self):
        cdef bint val
        wrapper.storage_get_regression(&self._ptr, &val)
        return val
        
    @regression.setter
    def regression(self, bint val):
        wrapper.storage_set_regression(&self._ptr,  &val)
    
    @property
    def coefficient(self):
        var = Parameter._no_alloc()
        wrapper.storage_get_coefficient(&self._ptr, &var._ptr)
        return var

    @coefficient.setter
    def coefficient(self, Parameter var):
        wrapper.storage_set_coefficient(&self._ptr, &var._ptr)
    