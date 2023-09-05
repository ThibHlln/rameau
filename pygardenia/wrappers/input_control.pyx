import datetime
import numpy as np
from numpy cimport ndarray, int32_t
from pygardenia.wrappers.input cimport Input
cimport pygardenia.wrappers.mod_main as mod_main
from pygardenia.wrappers.serde_error cimport ErrorType
from libc.stdlib cimport malloc, free


cdef class InputControl:
    def __cinit__(self, bint alloc = True, **kwargs):
        if alloc:
            input_control_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False
        
        input_control_allocate_all_meteo_inputs(&self._ptr)

    def __dealloc__(self):
        if self._destroy:
            input_control_dealloc(&self._ptr)

    def _check_timesteps(self, Input var):
        input_control_check_timesteps(&self._ptr, &var._ptr)
        error = ErrorType(alloc=False)
        mod_main.mod_main_get_error(&error._ptr)
        if error.stat != 0:
            raise RuntimeError(error.message.decode("utf-8"))

    @property
    def nbasin(self):
        cdef int val
        input_control_get_nbasin(&self._ptr, &val)
        return val
        
    @nbasin.setter
    def nbasin(self, int val):
        input_control_set_nbasin(&self._ptr,  &val)
    
    @property
    def rainfall(self):
        var = Input(alloc=False)
        input_control_get_rainfall(&self._ptr, &var._ptr)
        return var

    @rainfall.setter
    def rainfall(self, Input var):
        input_control_set_rainfall(&self._ptr, &var._ptr)
    
    @property
    def pet(self):
        var = Input(alloc=False)
        input_control_get_pet(&self._ptr, &var._ptr)
        return var

    @pet.setter
    def pet(self, Input var):
        input_control_set_pet(&self._ptr, &var._ptr)

    @property
    def snow(self):
        var = Input(alloc=False)
        input_control_get_snow(&self._ptr, &var._ptr)
        return var

    @snow.setter
    def snow(self, Input var):
        input_control_set_snow(&self._ptr, &var._ptr)

    @property
    def temperature(self):
        var = Input(alloc=False)
        input_control_get_temperature(&self._ptr, &var._ptr)
        return var

    @temperature.setter
    def temperature(self, Input var):
        input_control_set_temperature(&self._ptr, &var._ptr)

    @property
    def riverobs(self):
        var = Input(alloc=False)
        input_control_get_riverobs(&self._ptr, &var._ptr)
        return var

    @riverobs.setter
    def riverobs(self, Input var):
        input_control_set_riverobs(&self._ptr, &var._ptr)

    @property
    def riverpumping(self):
        var = Input(alloc=False)
        input_control_get_riverpumping(&self._ptr, &var._ptr)
        return var

    @riverpumping.setter
    def riverpumping(self, Input var):
        input_control_set_riverpumping(&self._ptr, &var._ptr)

    @property
    def groundwaterobs(self):
        var = Input(alloc=False)
        input_control_get_groundwaterobs(&self._ptr, &var._ptr)
        return var

    @groundwaterobs.setter
    def groundwaterobs(self, Input var):
        input_control_set_groundwaterobs(&self._ptr, &var._ptr)

    @property
    def groundwaterpumping(self):
        var = Input(alloc=False)
        input_control_get_groundwaterpumping(&self._ptr, &var._ptr)
        return var

    @groundwaterpumping.setter
    def groundwaterpumping(self, Input var):
        input_control_set_groundwaterpumping(&self._ptr, &var._ptr)