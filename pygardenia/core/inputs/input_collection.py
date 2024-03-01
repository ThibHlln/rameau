"""
Input collection
----------------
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

InputType = Optional[Union[np.ndarray, Input, pd.DataFrame]]

class InputCollection(AbstractWrapper):
    """
    Collection of pygardenia.core.inputs.Input objects representing either
    meteorological, observations, or pumping data time series for a given set of
    watersheds.

    Data are passed to the constructor by keyword arguments which names refer to
    the type of data to store (e.g. rainfall, riverflow observations, etc.).
    Keyword arguments accept pygardenia.core.inputs.Input, numpy.ndarray or
    pandas.DataFrame. In the case of numpy.ndarray or pandas.DataFrame, data is
    converted into pygardenia.core.inputs.Input in the constructor.

    If a pandas.DataFrame with a pandas.DatetimeIndex as index is passed,
    this index is used to set the input dates.

    Parameters
    ----------
    rainfall : numpy.ndarray, pygardenia.core.inputs.Input, pandas.DataFrame, optional
        Time series of rainfall (mm).
    pet : numpy.ndarray, pygardenia.core.inputs.Input, pandas.DataFrame, optional
        Time series of potential evapotranspiration in mm.
    temperature : numpy.ndarray, pygardenia.core.inputs.Input, pandas.DataFrame, optional
        Time series of temperature (°C).
    snow : numpy.ndarray, pygardenia.core.inputs.Input, pandas.DataFrame, optional
        Time series of snow (mm).
    riverobs : numpy.ndarray, pygardenia.core.inputs.Input, pandas.DataFrame, optional
        Time series of riverflow observation (m3/s).
    groundwaterobs : numpy.ndarray, pygardenia.core.inputs.Input, pandas.DataFrame, optional
        Time series of groundwater level observation (m NGF).
    riverpumping : numpy.ndarray, pygardenia.core.inputs.Input, pandas.DataFrame, optional
        Time series of river pumping (m3/s).
    groundwaterpumping : numpy.ndarray, pygardenia.core.inputs.Input, pandas.DataFrame, optional
        Time series of groundwater level pumping (m3/s)
    dates : pandas.DatetimeIndex, optional
        If present, overrides the dates of all the inputs in the collection.
    
    Notes
    -----

    The consistency between each inputs (i.e. shapes of dates and data) is done
    when setting the collection of inputs to the pygardenia model either
    through the constructor or by attribute assignment.

    Columns number in pygardenia.core.Meteo correspond to the column number of
    the data stored in the rainfall, pet, snow and temperature inputs.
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
        kwargs = {}
        if dates is not None:
            if not isinstance(dates, pd.DatetimeIndex):
                raise TypeError(f"Type {type(var)} not allowed.")
            kwargs["dates"] = dates

        if isinstance(var, np.ndarray):
            var = Input(data=var, **kwargs)
        elif isinstance(var, pd.DataFrame):
            if isinstance(var.index, pd.DatetimeIndex) and not kwargs:
                var = Input(data=var.to_numpy(), dates=var.index)
            else:
                var = Input(data=var.to_numpy(), **kwargs)
        else:
            raise TypeError(f"Type {type(var)} not allowed.")

        return var

    @staticmethod
    def from_files(
            rainfall: str = '',
            pet: str = '',
            snow: str = '',
            temperature: str = '',
            riverobs: str = '',
            riverpumping: str = '',
            groundwaterobs: str = '',
            groundwaterpumping: str = '',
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
