"""
Input collection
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

class _InputDescriptor():
    """
    Input descriptor
    """
    def __init__(self, id):
        self._id = id

    @wrap_property(Input)
    def __get__(self, instance, type=None) -> Input:
        return instance._m.getInput(self._id)
    
    def __set__(self, instance, value) -> None:
        if np.size(value.data) != 0:
            instance._m.setInput(value._m, self._id)

class InputCollection(AbstractWrapper):
    """
    Collection of `Input` representing either meteorological, observations, or
    pumping data time series for a given set of watersheds.

    Data are passed to the constructor by keyword arguments which names refering
    to the data types to store (e.g. rainfall, riverflow observations, etc.).
    Keyword arguments accept `Input`, `ndarray` or `DataFrame`. In the case of
    `ndarray` or `DataFrame`, data is converted into `Input` in the constructor.

    If a `DataFrame` with a `DatetimeIndex` as index is passed, this index is
    used to set the input dates.

    Parameters
    ----------
    rainfall : `ndarray`, `Input` or `DataFrame`
        Time series of rainfall (mm).

    pet : `ndarray`, `Input` or `DataFrame`
        Time series of potential evapotranspiration in mm.

    temperature : `ndarray`, `Input` or `DataFrame`, optional
        Time series of temperature (°C).

    snow : `ndarray`, `Input` or `DataFrame`, optional
        Time series of snow (mm).

    riverobs : `ndarray`, `Input` or `DataFrame`, optional
        Time series of riverflow observation (m3/s).

    groundwaterobs : `ndarray`, `Input` or `DataFrame`, optional
        Time series of groundwater level observation (m NGF).

    riverpumping : `ndarray`, `Input` or `DataFrame`, optional
        Time series of river pumping (m3/s).

    groundwaterpumping : `ndarray`, `Input` or `DataFrame`, optional
        Time series of groundwater level pumping (m3/s)

    dates : `DatetimeIndex`, optional
        If present, overrides the dates of all the inputs in the collection.
    
    Returns
    -------
    `InputCollection`
    
    Notes
    -----
    The consistency between each inputs (i.e. shapes of dates and data) is done
    when setting the collection of inputs to the `Model` either through the
    constructor or by attribute assignment.

    Columns number in `Meteo` correspond to the column number of the data stored
    in the rainfall, pet, snow and temperature inputs.
    """

    _computed_attributes = (
        "rainfall", "pet", "snow", "temperature",
        "riverobs", "riverpumping", "groundwaterobs",
        "groundwaterpumping",
        "file_paths", "input_format"
    )
    _c_class = CInputCollection
    rainfall: Input = _InputDescriptor(0)
    pet: Input = _InputDescriptor(1)
    temperature: Input = _InputDescriptor(2)
    snow: Input = _InputDescriptor(3)
    riverobs: Input = _InputDescriptor(4)
    groundwaterobs: Input = _InputDescriptor(5)
    riverpumping: Input = _InputDescriptor(6)
    groundwaterpumping: Input = _InputDescriptor(7)

    def __init__(
            self,
            rainfall: InputType,
            pet: InputType,
            snow: InputType = None,
            temperature: InputType = None,
            riverobs: InputType = None,
            riverpumping: InputType = None,
            groundwaterobs: InputType = None,
            groundwaterpumping: InputType = None,
            dates: Optional[pd.DatetimeIndex] = None,
        ) -> None: 
        self._init_c()

        self.rainfall = self._build_input(rainfall, dates)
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
            rainfall: str,
            pet: str,
            temperature: str = '',
            snow: str = '',
            riverobs: str = '',
            riverpumping: str = '',
            groundwaterobs: str = '',
            groundwaterpumping: str = '',
            input_format: Optional[Union[dict, InputFormat]] = None
        ) -> InputCollection:
        """Create InputCollection from csv files.

        Parameters
        ----------
        rainfall : `str`, optional
            File path to rainfall data file.

        pet : `str`, optional
            File path to |PET| data file.

        temperature : `str`, optional
            File path to temperature data file.

        snow : `str`, optional
            File path to snow data file.

        riverobs : `str`, optional
            File path to river flow observation data file.

        groundwaterobs : `str`, optional
            File path to groundwater level observation data file.

        riverpumping : `str`, optional
            File path to river pumping data file.

        groundwaterpumping : `str`, optional
            File path to groundwater pumping data file.
        
        input_format : `dict` or `InputFormat`, optional
            Inputs format.

        Returns
        -------
        `InputCollection`
        """

        fake_data = np.ones((1,1))

        ic = InputCollection(fake_data, fake_data)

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
