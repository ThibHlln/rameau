import pandas as pd
import numpy as np

from pygardenia.wrappers.input cimport Input
from pygardenia.wrappers._utils import _check_kwargs
cimport pygardenia.wrappers.mod_main as mod_main
from pygardenia.wrappers.serde_error cimport ErrorType
cimport pygardenia.wrappers.input_control as wrapper

cdef class InputControl:
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.input_control_alloc(&self._ptr)
            wrapper.input_control_allocate_all_meteo_inputs(&self._ptr)

    def __dealloc__(self):
        if self._alloc:
            wrapper.input_control_dealloc(&self._ptr)

    def __init__(
            self,
            rainfall,
            pet,
            snow=None,
            temperature=None,
            riverobs=None,
            riverpumping=None,
            groundwaterobs=None,
            groundwaterpumping=None,
            dates=None,
        ):

        self.rainfall = self._construct_data(rainfall, dates)

        self.pet = self._construct_data(pet, dates)
        self._check_timesteps(self.pet)

        if snow is not None:
            self.snow = self._construct_data(snow, dates)
            self._check_timesteps(self.snow)

        if temperature is not None:
            self.temperature = self._construct_data(temperature, dates)
            self._check_timesteps(self.temperature)

        if riverobs is not None:
            self.riverobs = self._construct_data(riverobs, dates)
            self._check_timesteps(self.riverobs)

        if groundwaterobs is not None:
            self.groundwaterobs = self._construct_data(groundwaterobs, dates)
            self._check_timesteps(self.groundwaterobs)
            self.groundwaterobs.nodata = 9999

        if riverpumping is not None:
            self.riverpumping = self._construct_data(riverpumping, dates)
            self._check_timesteps(self.riverpumping)

        if groundwaterpumping is not None:
            self.groundwaterpumping = self._construct_data(groundwaterpumping, dates)
            self._check_timesteps(self.groundwaterpumping)

    @staticmethod
    cdef InputControl _no_alloc():
        cdef InputControl wrapper = InputControl.__new__(InputControl, _alloc=False)
        return wrapper

    def _construct_data(self, var, dates):
        if isinstance(var, np.ndarray):
            svar = Input(var)
        elif isinstance(var, Input):
            svar = var
        elif isinstance(var, pd.Series):
            svar = Input(
                var.to_numpy().reshape(-1, 1),
            )
            if isinstance(var.index, pd.DatetimeIndex):
                svar.dates = var.index
        elif isinstance(var, pd.DataFrame):
            svar = Input(
                var.to_numpy(),
            )
            if isinstance(var.index, pd.DatetimeIndex):
                svar.dates = var.index
        else:
            raise ValueError("InputControl constructor not properly called!")
        if dates is not None:
            if isinstance(dates, pd.DatetimeIndex):
                svar.dates = dates
            else:
                raise TypeError(
                    "dates must be a pandas.DatetimeIndex."
                )
        return svar

    def _check_timesteps(self, Input var):
        wrapper.input_control_check_timesteps(&self._ptr, &var._ptr)
        error = ErrorType._no_alloc()
        mod_main.mod_main_get_error(&error._ptr)
        if error.stat != 0:
            raise RuntimeError(error.message.decode("utf-8"))

    @property
    def nbasin(self):
        cdef int val
        wrapper.input_control_get_nbasin(&self._ptr, &val)
        return val
        
    @nbasin.setter
    def nbasin(self, int val):
        wrapper.input_control_set_nbasin(&self._ptr,  &val)
    
    @property
    def rainfall(self):
        var = Input._no_alloc()
        wrapper.input_control_get_rainfall(&self._ptr, &var._ptr)
        return var

    @rainfall.setter
    def rainfall(self, Input var):
        wrapper.input_control_set_rainfall(&self._ptr, &var._ptr)
    
    @property
    def pet(self):
        var = Input._no_alloc()
        wrapper.input_control_get_pet(&self._ptr, &var._ptr)
        return var

    @pet.setter
    def pet(self, Input var):
        wrapper.input_control_set_pet(&self._ptr, &var._ptr)

    @property
    def snow(self):
        var = Input._no_alloc()
        wrapper.input_control_get_snow(&self._ptr, &var._ptr)
        return var

    @snow.setter
    def snow(self, Input var):
        wrapper.input_control_set_snow(&self._ptr, &var._ptr)

    @property
    def temperature(self):
        var = Input._no_alloc()
        wrapper.input_control_get_temperature(&self._ptr, &var._ptr)
        return var

    @temperature.setter
    def temperature(self, Input var):
        wrapper.input_control_set_temperature(&self._ptr, &var._ptr)

    @property
    def riverobs(self):
        var = Input._no_alloc()
        wrapper.input_control_get_riverobs(&self._ptr, &var._ptr)
        return var

    @riverobs.setter
    def riverobs(self, Input var):
        wrapper.input_control_set_riverobs(&self._ptr, &var._ptr)

    @property
    def riverpumping(self):
        var = Input._no_alloc()
        wrapper.input_control_get_riverpumping(&self._ptr, &var._ptr)
        return var

    @riverpumping.setter
    def riverpumping(self, Input var):
        wrapper.input_control_set_riverpumping(&self._ptr, &var._ptr)

    @property
    def groundwaterobs(self):
        var = Input._no_alloc()
        wrapper.input_control_get_groundwaterobs(&self._ptr, &var._ptr)
        return var

    @groundwaterobs.setter
    def groundwaterobs(self, Input var):
        wrapper.input_control_set_groundwaterobs(&self._ptr, &var._ptr)

    @property
    def groundwaterpumping(self):
        var = Input._no_alloc()
        wrapper.input_control_get_groundwaterpumping(&self._ptr, &var._ptr)
        return var

    @groundwaterpumping.setter
    def groundwaterpumping(self, Input var):
        wrapper.input_control_set_groundwaterpumping(&self._ptr, &var._ptr)