from pygardenia.wrappers.parameter cimport Parameter
from pygardenia.wrappers.utils import _check_kwargs, _construct_type
cimport pygardenia.wrappers.prog_res as wrapper

cdef class ProgressiveReservoir:
    def __cinit__(self, **kwargs):
        alloc = kwargs.get("alloc", True)
        if alloc:
            wrapper.edijatno_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False

    def __init__(
            self,
            capacity: dict | Parameter = None,
            pet_decrease: bool = None,
            **kwargs
        ):
        super().__init__()

        _check_kwargs(
            kwargs,
            ["alloc", "capacity", "pet_decrease"]
        )

        if capacity is not None:
            self.capacity = _construct_type(capacity, Parameter)

        if isinstance(pet_decrease, bool):
            self.pet_decrease = pet_decrease

    
    def __dealloc__(self):
        if self._destroy:
            wrapper.edijatno_dealloc(&self._ptr)
    
    @property
    def capacity(self):
        var = Parameter(alloc=False)
        wrapper.edijatno_get_capacity(&self._ptr, &var._ptr)
        return var

    @capacity.setter
    def capacity(self, Parameter var):
        wrapper.edijatno_set_capacity(&self._ptr, &var._ptr)
    
    @property
    def pet_decrease(self):
        cdef bint var
        wrapper.edijatno_get_pet_decrease(&self._ptr, &var)
        return var

    @pet_decrease.setter
    def pet_decrease(self, bint var):
        wrapper.edijatno_set_pet_decrease(&self._ptr, &var)
    