from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
from pygardenia.wrappers.parameters.parameter cimport Parameter
from pygardenia.wrappers._utils import _build_type
cimport pygardenia.wrappers.parameters.surface.thornthwaite_reservoir as wrapper

cdef class ThornthwaiteReservoir(_BaseWrapperClass):
    __slots__ = ("capacity",)
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.thorn_res_alloc(&self._ptr)

    def __init__(self, capacity=None):
        if capacity is not None:
            self.capacity = _build_type(capacity, Parameter)
    
    def __dealloc__(self):
        if self._alloc:
            wrapper.thorn_res_dealloc(&self._ptr)

    @staticmethod
    cdef ThornthwaiteReservoir _no_alloc():
        cdef ThornthwaiteReservoir wrapper = ThornthwaiteReservoir.__new__(ThornthwaiteReservoir, _alloc=False)
        return wrapper
    
    @property
    def capacity(self):
        var = Parameter._no_alloc()
        wrapper.thorn_res_get_capacity(&self._ptr, &var._ptr)
        return var

    @capacity.setter
    def capacity(self, Parameter var):
        wrapper.thorn_res_set_capacity(&self._ptr, &var._ptr)
    