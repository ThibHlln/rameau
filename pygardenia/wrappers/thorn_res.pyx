from pygardenia.wrappers.parameter cimport Parameter
from pygardenia.wrappers.utils import _check_kwargs, _construct_type
cimport pygardenia.wrappers.thorn_res as wrapper

cdef class ThornthwaiteReservoir:
    def __cinit__(self, **kwargs):
        alloc = kwargs.get("alloc", True)
        if alloc:
            wrapper.thorn_res_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False

    def __init__(
            self,
            capacity: dict | Parameter = None,
            **kwargs
        ):
        super().__init__()

        _check_kwargs(
            kwargs,
            ["alloc", "capacity"]
        )

        if capacity is not None:
            self.capacity = _construct_type(capacity, Parameter)
    
    def __dealloc__(self):
        if self._destroy:
            wrapper.thorn_res_dealloc(&self._ptr)
    
    @property
    def capacity(self):
        var = Parameter(alloc=False)
        wrapper.thorn_res_get_capacity(&self._ptr, &var._ptr)
        return var

    @capacity.setter
    def capacity(self, Parameter var):
        wrapper.thorn_res_set_capacity(&self._ptr, &var._ptr)
    