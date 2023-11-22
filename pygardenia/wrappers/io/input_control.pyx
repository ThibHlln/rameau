import pandas as pd
import numpy as np
cimport numpy as np
from numpy cimport ndarray

import pygardenia as pg

from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
from pygardenia.wrappers.io.input cimport Input
from pygardenia.wrappers.parameters.files cimport Files
from pygardenia.wrappers.parameters.input_format cimport InputFormat
from pygardenia.wrappers.parameters.tree cimport Tree
cimport pygardenia.wrappers.io.input_control as wrapper
cimport pygardenia.wrappers.mod_main as mod_main
from pygardenia.wrappers.records.serde_error cimport ErrorType
from pygardenia.wrappers._utils import _build_type

cdef class InputControl(_BaseWrapperClass):
    __slots__ = (
        "rainfall", "pet", "snow", "temperature",
        "riverobs", "riverpumping", "groundwaterobs",
        "groundwaterpumping",
        "files", "input_format"
    )
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.input_control_alloc(&self._ptr)

    def __dealloc__(self):
        if self._alloc:
            wrapper.input_control_dealloc(&self._ptr)

    def __init__(
            self,
            rainfall=None,
            pet=None,
            snow=None,
            temperature=None,
            riverobs=None,
            riverpumping=None,
            groundwaterobs=None,
            groundwaterpumping=None,
            dates=None
        ):

        self.input_format = pg.InputFormat()
        wrapper.input_control_allocate_all_meteo_inputs(&self._ptr)

        if rainfall is not None:
            self.rainfall = self._construct_data(rainfall, dates)

        if pet is not None:
            self.pet = self._construct_data(pet, dates)

        if snow is not None:
            self.snow = self._construct_data(snow, dates)

        if temperature is not None:
            self.temperature = self._construct_data(temperature, dates)

        if riverobs is not None:
            self.riverobs = self._construct_data(riverobs, dates)

        if groundwaterobs is not None:
            self.groundwaterobs = self._construct_data(groundwaterobs, dates)
            self.groundwaterobs.nodata = 9999

        if riverpumping is not None:
            self.riverpumping = self._construct_data(riverpumping, dates)

        if groundwaterpumping is not None:
            self.groundwaterpumping = self._construct_data(groundwaterpumping, dates)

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
            raise TypeError(f"Type {type(var)} not allowed.")
        if dates is not None:
            if not isinstance(dates, pd.DatetimeIndex):
                raise TypeError(f"Type {type(var)} not allowed.")
            svar.dates = dates
        return svar

    @staticmethod
    cdef InputControl _no_alloc():
        cdef InputControl wrapper = InputControl.__new__(InputControl, _alloc=False)
        return wrapper

    @staticmethod
    def from_files(
            nbasin,
            rainfall='',
            pet='',
            snow='',
            temperature='',
            riverobs='',
            riverpumping='',
            groundwaterobs='',
            groundwaterpumping='',
            input_format=None
        ):
        cdef InputControl var = InputControl.__new__(InputControl)
        cdef int d

        if input_format is not None:
            var.input_format = _build_type(input_format, pg.InputFormat)
        else:
            var.input_format = pg.InputFormat()

        files = Files(
            rainfall, pet, temperature, snow,
            riverobs, riverpumping, groundwaterobs,
            groundwaterpumping
        )
        var.files = files

        wrapper.input_control_allocate_all_meteo_inputs(&var._ptr)

        d = nbasin
        wrapper.input_control_read_data_from_files(&var._ptr, &files._ptr, &d)
        error = ErrorType._no_alloc()
        mod_main.mod_main_get_error(&error._ptr)
        if error.stat != 0:
            raise RuntimeError(error.message.decode("utf-8"))
        return var

    @property
    def files(self):
        var = Files._no_alloc()
        wrapper.input_control_get_filenames(&self._ptr, &var._ptr)
        return var
    
    @files.setter
    def files(self, Files var):
        wrapper.input_control_set_filenames(&self._ptr, &var._ptr)
    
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

    @property
    def input_format(self):
        var = InputFormat._no_alloc()
        wrapper.input_control_get_input_format(&self._ptr, &var._ptr)
        return var

    @input_format.setter
    def input_format(self, InputFormat var):
        wrapper.input_control_set_input_format(&self._ptr, &var._ptr)