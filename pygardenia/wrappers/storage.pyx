from pygardenia.wrappers.parameter cimport Parameter
cimport pygardenia.wrappers.storage as wrapper
from pygardenia.wrappers.utils import _check_kwargs, _construct_type

cdef class Storage:
    def __cinit__(self, **kwargs):
        alloc = kwargs.get("alloc", True)
        if alloc:
            wrapper.storage_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False
    
    def __dealloc__(self):
        if self._destroy:
            wrapper.storage_dealloc(&self._ptr)

    def __init__(
            self,
            coefficient: dict | Parameter = None,
            regression: bool = None,
            **kwargs
        ):

        _check_kwargs(
            kwargs,
            ["coefficient", "regression"]
        )

        if coefficient is not None:
            self.coefficient = _construct_type(coefficient, Parameter)

        if isinstance(regression, bool):
            self.regression = regression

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
        var = Parameter(alloc=False)
        wrapper.storage_get_coefficient(&self._ptr, &var._ptr)
        return var

    @coefficient.setter
    def coefficient(self, Parameter var):
        wrapper.storage_set_coefficient(&self._ptr, &var._ptr)
    