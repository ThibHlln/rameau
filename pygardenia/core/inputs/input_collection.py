"""This module contains the InputCollection class in Pygardenia.

.. codeauthor:: J.P. Vergnes, BRGM French Geological Survey.
"""
from __future__ import annotations

from typing import Optional, Union

import numpy as np
import pandas as pd

from pygardenia.wrapper import CInputCollection

from pygardenia.core import FilePaths
from pygardenia.core.inputs import Input, InputFormat
from pygardenia.core._abstract_wrapper import AbstractWrapper
from pygardenia.core._utils import _build_type, wrap_property

InputType = Optional[Union[np.ndarray, Input, pd.Series, pd.DataFrame]]

class InputCollection(AbstractWrapper):
    """Class that initiates an InputCollection in pygardenia.
    
    Parameters
    ----------
    rainfall: dict or :py:class:`pygardenia.core.inputs.Input`, optional
    pet: dict or :py:class:`pygardenia.core.inputs.Input`, optional
    temperature: dict or :py:class:`pygardenia.core.inputs.Input`, optional
    snow: dict or :py:class:`pygardenia.core.inputs.Input`, optional
    riverobs: dict or :py:class:`pygardenia.core.inputs.Input`, optional
    groundwaterobs: dict or :py:class:`pygardenia.core.inputs.Input`, optional
    riverpumping: dict or :py:class:`pygardenia.core.inputs.Input`, optional
    groundwaterpumping: dict or :py:class:`pygardenia.core.inputs.Input`, optional
    """

    _computed_attributes = (
        "rainfall", "pet", "snow", "temperature",
        "riverobs", "riverpumping", "groundwaterobs",
        "groundwaterpumping",
        "file_paths", "input_format"
    )
    _c_class = CInputCollection

    def __init__(
            self,
            rainfall: InputType = None,
            pet: InputType = None,
            snow: InputType = None,
            temperature: InputType = None,
            riverobs: InputType = None,
            riverpumping: InputType = None,
            groundwaterobs: InputType = None,
            groundwaterpumping: InputType = None,
            dates: Optional[pd.DatetimeIndex] = None,
        ) -> None: 
        self._init_c()

        if rainfall is not None:
            self.rainfall = self._build_input(rainfall, dates)

        if pet is not None:
            self.pet = self._build_input(pet, dates)

        if snow is not None:
            self.snow = self._build_input(snow, dates)

        if temperature is not None:
            self.temperature = self._build_input(temperature, dates)

        if riverobs is not None:
            self.riverobs = self._build_input(riverobs, dates)

        if groundwaterobs is not None:
            self.groundwaterobs = self._build_input(groundwaterobs, dates)

        if riverpumping is not None:
            self.riverpumping = self._build_input(riverpumping, dates)

        if groundwaterpumping is not None:
            self.groundwaterpumping = self._build_input(groundwaterpumping, dates)
        
        self.input_format = InputFormat()
    
    def _build_input(self, var, dates):
        if isinstance(var, np.ndarray):
            var2 = Input(data=var)
        elif isinstance(var, Input):
            var2 = var
        elif isinstance(var, pd.Series):
            var2 = Input(var.to_numpy().reshape(-1, 1))
            if isinstance(var.index, pd.DatetimeIndex):
                var2.dates = var.index
        elif isinstance(var, pd.DataFrame):
            var2 = Input(data=var.to_numpy())
            if isinstance(var.index, pd.DatetimeIndex):
                var2.dates = var.index
        else:
            raise TypeError(f"Type {type(var)} not allowed.")
        if dates is not None:
            if not isinstance(dates, pd.DatetimeIndex):
                raise TypeError(f"Type {type(var)} not allowed.")
            var2.dates = dates
        return var2

    @staticmethod
    def from_files(
            rainfall: str = '',
            pet: str = '',
            snow:str = '',
            temperature:str = '',
            riverobs:str = '',
            riverpumping:str = '',
            groundwaterobs:str = '',
            groundwaterpumping:str = '',
            input_format: Optional[Union[dict, InputFormat]] = None
        ) -> InputCollection:

        ic = InputCollection()

        ic.file_paths = FilePaths(
            rainfall=rainfall, pet=pet,
            temperature=temperature, snow=snow,
            riverobs=riverobs, riverpumping=riverpumping,
            groundwaterobs=groundwaterobs,
            groundwaterpumping=groundwaterpumping
        )

        if input_format is not None:
            input_format = _build_type(input_format, InputFormat)
            ic.input_format = input_format
        
        e = ic._m.from_files()
        if e.getStat() != 0:
            raise RuntimeError(e.getMessage())
        return ic
    
    @property
    @wrap_property(Input)
    def rainfall(self) -> Input:
        return self._m.getRainfall()

    @rainfall.setter
    def rainfall(self, v: Input) -> None:
        if np.size(v.data) != 0:
            self._m.setRainfall(v._m)

    @property
    @wrap_property(Input)
    def pet(self) -> Input:
        return self._m.getPET()

    @pet.setter
    def pet(self, v: Input) -> None:
        if np.size(v.data) != 0:
            self._m.setPET(v._m)

    @property
    @wrap_property(Input)
    def snow(self) -> Input:
        return self._m.getSnow()

    @snow.setter
    def snow(self, v: Input) -> None:
        if np.size(v.data) != 0:
            self._m.setSnow(v._m)

    @property
    @wrap_property(Input)
    def temperature(self) -> Input:
        return self._m.getTemperature()

    @temperature.setter
    def temperature(self, v: Input) -> None:
        if np.size(v.data) != 0:
            self._m.setTemperature(v._m)

    @property
    @wrap_property(Input)
    def riverobs(self) -> Input:
        return self._m.getRiverobs()

    @riverobs.setter
    def riverobs(self, v: Input) -> None:
        if np.size(v.data) != 0:
            self._m.setRiverobs(v._m)

    @property
    @wrap_property(Input)
    def riverpumping(self) -> Input:
        return self._m.getRiverpumping()

    @riverpumping.setter
    def riverpumping(self, v: Input) -> None:
        if np.size(v.data) != 0:
            self._m.setRiverpumping(v._m)

    @property
    @wrap_property(Input)
    def groundwaterobs(self) -> Input:
        return self._m.getGroundwaterobs()

    @groundwaterobs.setter
    def groundwaterobs(self, v: Input) -> None:
        if np.size(v.data) != 0:
            self._m.setGroundwaterobs(v._m)

    @property
    @wrap_property(Input)
    def groundwaterpumping(self) -> Input:
        return self._m.getGroundwaterpumping()

    @groundwaterpumping.setter
    def groundwaterpumping(self, v: Input) -> None:
        if np.size(v.data) != 0:
            self._m.setGroundwaterpumping(v._m)

    @property
    @wrap_property(Input)
    def groundwaterpumping(self) -> Input:
        return self._m.getGroundwaterpumping()

    @groundwaterpumping.setter
    def groundwaterpumping(self, v: Input) -> None:
        if np.size(v.data) != 0:
            self._m.setGroundwaterpumping(v._m)

    @property
    @wrap_property(InputFormat)
    def input_format(self) -> InputFormat:
        return self._m.getInputFormat()

    @input_format.setter
    def input_format(self, v: InputFormat) -> None:
        self._m.setInputFormat(v._m)

    @property
    @wrap_property(FilePaths)
    def file_paths(self) -> FilePaths:
        return self._m.getFiles()

    @file_paths.setter
    def file_paths(self, v: FilePaths) -> None:
        self._m.setFiles(v._m)
