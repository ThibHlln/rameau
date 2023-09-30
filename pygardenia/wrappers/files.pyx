cimport pygardenia.wrappers.files as wrapper
from pygardenia.wrappers._utils import _check_str
from libc.stdlib cimport malloc, free

cdef class Files:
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
    ):
        _check_str(rainfall)
        self.rainfall = rainfall.encode("utf-8")
        _check_str(pet)
        self.pet = pet.encode("utf-8")
        _check_str(snow)
        self.snow = snow.encode("utf-8")
        _check_str(temperature)
        self.temperature = temperature.encode("utf-8")
        _check_str(tree)
        self.tree = tree.encode("utf-8")
        _check_str(riverobs)
        self.riverobs = riverobs.encode("utf-8")
        _check_str(riverpumping)
        self.riverpumping = riverpumping.encode("utf-8")
        _check_str(groundwaterobs)
        self.groundwaterobs = groundwaterobs.encode("utf-8")
        _check_str(groundwaterpumping)
        self.groundwaterpumping = groundwaterpumping.encode("utf-8")

    def __eq__(self, Files other):
        return (
            self.snow == other.snow and
            self.pet == other.pet and
            self.rainfall == other.rainfall and
            self.temperature == other.temperature and
            self.tree == other.tree and
            self.riverobs == other.riverobs and
            self.riverpumping == other.riverpumping and
            self.groundwaterobs == other.groundwaterobs and
            self.groundwaterpumping == other.groundwaterpumping
        )

    @staticmethod
    cdef Files _no_alloc():
        cdef Files wrapper = Files.__new__(Files, _alloc=False)
        return wrapper
    
    @property
    def rainfall(self):
        cdef int l
        wrapper.files_get_rainfall_size(&self._ptr, &l)
        cdef char* var = <char *> malloc((l + 1) * sizeof(char))
        wrapper.files_get_rainfall(&self._ptr, var, &l)
        cdef bytes py_string
        py_string = var
        free(var)
        return py_string.decode("utf-8")

    @rainfall.setter
    def rainfall(self, char *var):
        cdef int l = len(var)
        wrapper.files_set_rainfall(&self._ptr, var, &l)
    
    @property
    def pet(self):
        cdef int l
        wrapper.files_get_pet_size(&self._ptr, &l)
        cdef char* var = <char *> malloc((l + 1) * sizeof(char))
        wrapper.files_get_pet(&self._ptr, var, &l)
        cdef bytes py_string
        py_string = var
        free(var)
        return py_string.decode("utf-8")

    @pet.setter
    def pet(self, char *var):
        cdef int l = len(var)
        wrapper.files_set_pet(&self._ptr, var, &l)
    
    @property
    def snow(self):
        cdef int l
        wrapper.files_get_snow_size(&self._ptr, &l)
        cdef char* var = <char *> malloc((l + 1) * sizeof(char))
        wrapper.files_get_snow(&self._ptr, var, &l)
        cdef bytes py_string
        py_string = var
        free(var)
        return py_string.decode("utf-8")

    @snow.setter
    def snow(self, char *var):
        cdef int l = len(var)
        wrapper.files_set_snow(&self._ptr, var, &l)

    @property
    def temperature(self):
        cdef int l
        wrapper.files_get_temperature_size(&self._ptr, &l)
        cdef char* var = <char *> malloc((l + 1) * sizeof(char))
        wrapper.files_get_temperature(&self._ptr, var, &l)
        cdef bytes py_string
        py_string = var
        free(var)
        return py_string.decode("utf-8")

    @temperature.setter
    def temperature(self, char *var):
        cdef int l = len(var)
        wrapper.files_set_temperature(&self._ptr, var, &l)

    @property
    def riverobs(self):
        cdef int l
        wrapper.files_get_riverobs_size(&self._ptr, &l)
        cdef char* var = <char *> malloc((l + 1) * sizeof(char))
        wrapper.files_get_riverobs(&self._ptr, var, &l)
        cdef bytes py_string
        py_string = var
        free(var)
        return py_string.decode("utf-8")

    @riverobs.setter
    def riverobs(self, char *var):
        cdef int l = len(var)
        wrapper.files_set_riverobs(&self._ptr, var, &l)

    @property
    def riverpumping(self):
        cdef int l
        wrapper.files_get_riverpumping_size(&self._ptr, &l)
        cdef char* var = <char *> malloc((l + 1) * sizeof(char))
        wrapper.files_get_riverpumping(&self._ptr, var, &l)
        cdef bytes py_string
        py_string = var
        free(var)
        return py_string.decode("utf-8")

    @riverpumping.setter
    def riverpumping(self, char *var):
        cdef int l = len(var)
        wrapper.files_set_riverpumping(&self._ptr, var, &l)

    @property
    def groundwaterobs(self):
        cdef int l
        wrapper.files_get_groundwaterobs_size(&self._ptr, &l)
        cdef char* var = <char *> malloc((l + 1) * sizeof(char))
        wrapper.files_get_groundwaterobs(&self._ptr, var, &l)
        cdef bytes py_string
        py_string = var
        free(var)
        return py_string.decode("utf-8")

    @groundwaterobs.setter
    def groundwaterobs(self, char *var):
        cdef int l = len(var)
        wrapper.files_set_groundwaterobs(&self._ptr, var, &l)

    @property
    def groundwaterpumping(self):
        cdef int l
        wrapper.files_get_groundwaterpumping_size(&self._ptr, &l)
        cdef char* var = <char *> malloc((l + 1) * sizeof(char))
        wrapper.files_get_groundwaterpumping(&self._ptr, var, &l)
        cdef bytes py_string
        py_string = var
        free(var)
        return py_string.decode("utf-8")

    @groundwaterpumping.setter
    def groundwaterpumping(self, char *var):
        cdef int l = len(var)
        wrapper.files_set_groundwaterpumping(&self._ptr, var, &l)

    @property
    def tree(self):
        cdef int l
        wrapper.files_get_tree_size(&self._ptr, &l)
        cdef char* var = <char *> malloc((l + 1) * sizeof(char))
        wrapper.files_get_tree(&self._ptr, var, &l)
        cdef bytes py_string
        py_string = var
        free(var)
        return py_string.decode("utf-8")

    @tree.setter
    def tree(self, char *var):
        cdef int l = len(var)
        wrapper.files_set_tree(&self._ptr, var, &l)