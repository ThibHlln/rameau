from pygardenia.wrappers.parameter cimport Parameter
from pygardenia.wrappers._utils import _construct_type
cimport pygardenia.wrappers.prog_res as wrapper
from pygardenia.wrappers._utils import _check_bool

cdef class ProgressiveReservoir:
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.edijatno_alloc(&self._ptr)
    
    def __dealloc__(self):
        if self._alloc:
            wrapper.edijatno_dealloc(&self._ptr)

    def __init__(self, capacity = None, pet_decrease = False):
        if capacity is not None:
            self.capacity = _construct_type(capacity, Parameter)

        _check_bool(pet_decrease)
        self.pet_decrease = pet_decrease

    def __eq__(self, ProgressiveReservoir other):
        return (
            self.capacity == other.capacity and
            self.pet_decrease == other.pet_decrease
        )

    @staticmethod
    cdef ProgressiveReservoir _no_alloc():
        cdef ProgressiveReservoir wrapper = ProgressiveReservoir.__new__(ProgressiveReservoir, _alloc=False)
        return wrapper
    
    @property
    def capacity(self):
        var = Parameter._no_alloc()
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
    