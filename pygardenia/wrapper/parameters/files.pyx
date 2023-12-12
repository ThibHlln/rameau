from libc.stdlib cimport malloc, free

from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
cimport pygardenia.wrappers.parameters.files as wrapper
from pygardenia.wrappers._utils import _check_str

cdef class Files(_BaseWrapperClass):
    __slots__ = (
        "rainfall", "pet", "temperature",
        "snow", "riverobs", "riverpumping",
        "groundwaterobs", "groundwaterpumping",
        "tree", "states"
    )
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.files_alloc(&self._ptr)
    
    def __dealloc__(self):
        if self._alloc:
            wrapper.files_dealloc(&self._ptr)

    def __init__(
        self,
        rainfall='',
        pet='',
        temperature='',
        snow='',
        riverobs='',
        riverpumping='',
        groundwaterobs='',
        groundwaterpumping='',
        tree='',
        states=''
    ):
        _check_str(rainfall)
        self.rainfall = rainfall
        _check_str(pet)
        self.pet = pet
        _check_str(snow)
        self.snow = snow
        _check_str(temperature)
        self.temperature = temperature
        _check_str(tree)
        self.tree = tree
        _check_str(riverobs)
        self.riverobs = riverobs
        _check_str(riverpumping)
        self.riverpumping = riverpumping
        _check_str(groundwaterobs)
        self.groundwaterobs = groundwaterobs
        _check_str(groundwaterpumping)
        self.groundwaterpumping = groundwaterpumping
        _check_str(states)
        self.states = states

    @staticmethod
    cdef Files _no_alloc():
        cdef Files wrapper = Files.__new__(Files, _alloc=False)
        return wrapper
    
    @property
    def rainfall(self):
        cdef int d
        wrapper.files_get_rainfall_size(&self._ptr, &d)
        cdef char* var = <char *> malloc((d + 1) * sizeof(char))
        wrapper.files_get_rainfall(&self._ptr, var, &d)
        cdef bytes py_string
        py_string = var
        free(var)
        return py_string.decode("utf-8")

    @rainfall.setter
    def rainfall(self, str var):
        bvar = var.encode("utf-8")
        cdef char* cvar
        cvar = bvar
        cdef int d = len(cvar)
        wrapper.files_set_rainfall(&self._ptr, cvar, &d)
    
    @property
    def pet(self):
        cdef int d
        wrapper.files_get_pet_size(&self._ptr, &d)
        cdef char* var = <char *> malloc((d + 1) * sizeof(char))
        wrapper.files_get_pet(&self._ptr, var, &d)
        cdef bytes py_string
        py_string = var
        free(var)
        return py_string.decode("utf-8")

    @pet.setter
    def pet(self, str var):
        bvar = var.encode("utf-8")
        cdef char* cvar
        cvar = bvar
        cdef int d = len(cvar)
        wrapper.files_set_pet(&self._ptr, cvar, &d)
    
    @property
    def snow(self):
        cdef int d
        wrapper.files_get_snow_size(&self._ptr, &d)
        cdef char* var = <char *> malloc((d + 1) * sizeof(char))
        wrapper.files_get_snow(&self._ptr, var, &d)
        cdef bytes py_string
        py_string = var
        free(var)
        return py_string.decode("utf-8")

    @snow.setter
    def snow(self, str var):
        bvar = var.encode("utf-8")
        cdef char* cvar
        cvar = bvar
        cdef int d = len(cvar)
        wrapper.files_set_snow(&self._ptr, cvar, &d)

    @property
    def temperature(self):
        cdef int d
        wrapper.files_get_temperature_size(&self._ptr, &d)
        cdef char* var = <char *> malloc((d + 1) * sizeof(char))
        wrapper.files_get_temperature(&self._ptr, var, &d)
        cdef bytes py_string
        py_string = var
        free(var)
        return py_string.decode("utf-8")

    @temperature.setter
    def temperature(self, str var):
        bvar = var.encode("utf-8")
        cdef char* cvar
        cvar = bvar
        cdef int d = len(cvar)
        wrapper.files_set_temperature(&self._ptr, cvar, &d)

    @property
    def riverobs(self):
        cdef int d
        wrapper.files_get_riverobs_size(&self._ptr, &d)
        cdef char* var = <char *> malloc((d + 1) * sizeof(char))
        wrapper.files_get_riverobs(&self._ptr, var, &d)
        cdef bytes py_string
        py_string = var
        free(var)
        return py_string.decode("utf-8")

    @riverobs.setter
    def riverobs(self, str var):
        bvar = var.encode("utf-8")
        cdef char* cvar
        cvar = bvar
        cdef int d = len(cvar)
        wrapper.files_set_riverobs(&self._ptr, cvar, &d)

    @property
    def riverpumping(self):
        cdef int d
        wrapper.files_get_riverpumping_size(&self._ptr, &d)
        cdef char* var = <char *> malloc((d + 1) * sizeof(char))
        wrapper.files_get_riverpumping(&self._ptr, var, &d)
        cdef bytes py_string
        py_string = var
        free(var)
        return py_string.decode("utf-8")

    @riverpumping.setter
    def riverpumping(self, str var):
        bvar = var.encode("utf-8")
        cdef char* cvar
        cvar = bvar
        cdef int d = len(cvar)
        wrapper.files_set_riverpumping(&self._ptr, cvar, &d)

    @property
    def groundwaterobs(self):
        cdef int d
        wrapper.files_get_groundwaterobs_size(&self._ptr, &d)
        cdef char* var = <char *> malloc((d + 1) * sizeof(char))
        wrapper.files_get_groundwaterobs(&self._ptr, var, &d)
        cdef bytes py_string
        py_string = var
        free(var)
        return py_string.decode("utf-8")

    @groundwaterobs.setter
    def groundwaterobs(self, str var):
        bvar = var.encode("utf-8")
        cdef char* cvar
        cvar = bvar
        cdef int d = len(cvar)
        wrapper.files_set_groundwaterobs(&self._ptr, cvar, &d)

    @property
    def groundwaterpumping(self):
        cdef int d
        wrapper.files_get_groundwaterpumping_size(&self._ptr, &d)
        cdef char* var = <char *> malloc((d + 1) * sizeof(char))
        wrapper.files_get_groundwaterpumping(&self._ptr, var, &d)
        cdef bytes py_string
        py_string = var
        free(var)
        return py_string.decode("utf-8")

    @groundwaterpumping.setter
    def groundwaterpumping(self, str var):
        bvar = var.encode("utf-8")
        cdef char* cvar
        cvar = bvar
        cdef int d = len(cvar)
        wrapper.files_set_groundwaterpumping(&self._ptr, cvar, &d)

    @property
    def tree(self):
        cdef int d
        wrapper.files_get_tree_size(&self._ptr, &d)
        cdef char* var = <char *> malloc((d + 1) * sizeof(char))
        wrapper.files_get_tree(&self._ptr, var, &d)
        cdef bytes py_string
        py_string = var
        free(var)
        return py_string.decode("utf-8")

    @tree.setter
    def tree(self, str var):
        bvar = var.encode("utf-8")
        cdef char* cvar
        cvar = bvar
        cdef int d = len(cvar)
        wrapper.files_set_tree(&self._ptr, cvar, &d)

    @property
    def states(self):
        cdef int d
        wrapper.files_get_states_size(&self._ptr, &d)
        cdef char* var = <char *> malloc((d + 1) * sizeof(char))
        wrapper.files_get_states(&self._ptr, var, &d)
        cdef bytes py_string
        py_string = var
        free(var)
        return py_string.decode("utf-8")

    @states.setter
    def states(self, str var):
        bvar = var.encode("utf-8")
        cdef char* cvar
        cvar = bvar
        cdef int d = len(cvar)
        wrapper.files_set_states(&self._ptr, cvar, &d)