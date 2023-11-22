import numpy as np
cimport numpy as np
from numpy cimport ndarray
from libc.stdlib cimport malloc, free

from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
from pygardenia.wrappers.states.states cimport States
cimport pygardenia.wrappers.states.states_control as wrapper
from pygardenia.wrappers._utils import _build_type

cdef class StatesControl(_BaseWrapperClass):
    __slots__ = ( "states", )
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.states_control_alloc(&self._ptr)
    
    def __dealloc__(self):
        if self._alloc:
            wrapper.states_control_dealloc(&self._ptr)

    def __init__(self, states=np.array([States()])):
        if isinstance(states, list):
            if not bool(states):
                raise ValueError("Empty list not allowed!")
            for i, res in enumerate(states):
                if isinstance(res, dict):
                    states[i] = States(**res)
            self.states = np.array(states)
        elif isinstance(states, np.ndarray):
            if states.size == 0:
                raise ValueError("Empty numpy.ndarray not allowed!")
            for i, res in enumerate(states):
                if isinstance(res, dict):
                    states[i] = States(**res)
            self.states = states
        else:
            raise TypeError(f"Type {type(states)} not allowed.")

    @staticmethod
    cdef StatesControl _no_alloc():
        cdef StatesControl wrapper = StatesControl.__new__(StatesControl, _alloc=False)
        return wrapper
    
    @staticmethod
    def from_file(path):
        cdef StatesControl states = StatesControl.__new__(StatesControl)
        cdef int len1 = len(path)
        wrapper.states_control_sub_config_states_from_file(
            &states._ptr, path.encode('utf-8'), &len1
        )
        return states

    @property
    def states(self):
        cdef int d
        cdef bint alloc
        wrapper.states_control_get_states_size(&self._ptr, &d, &alloc)
        cdef ndarray var = np.empty((d, ), dtype=object)
        cdef void **ptr1 = <void **> malloc(d * sizeof(void *))
        if not ptr1:
            raise Exception("Malloc failed.")
        if alloc:
            wrapper.states_control_get_states(&self._ptr, ptr1, &d)
            for i in range(d):
                var1 = States._no_alloc()
                var1._ptr = ptr1[i]
                var[i] = var1
        free(ptr1)
        return np.array(var)

    @states.setter
    def states(self, ndarray[object, ndim=1] var):
        cdef int d
        d = var.shape[0]
        cdef void **ptr1 = <void **> malloc(d* sizeof(void *))
        cdef States tmp
        if d > 0:
            for i in range(d):
                tmp = var[i]
                ptr1[i] = tmp._ptr
            wrapper.states_control_set_states(&self._ptr, ptr1, &d)
        free(ptr1)