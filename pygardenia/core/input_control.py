import pandas as pd
import numpy as np
import pygardenia as pg
import pygardenia.wrappers.input_control as wrapper
from pygardenia.core.base import _check_kwargs

class InputControl(wrapper.InputControl):
    def __new__(cls, *args, **kwargs):
        return super().__new__(cls, **kwargs)

    def __init__(
            self,
            rainfall: np.ndarray | pg.Input | pd.Series | pd.DataFrame,
            pet: np.ndarray | pg.Input | pd.Series | pd.DataFrame,
            snow: None | np.ndarray | pg.Input | pd.Series | pd.DataFrame = None,
            temperature: None | np.ndarray | pg.Input | pd.Series | pd.DataFrame = None,
            riverobs: None | np.ndarray | pg.Input | pd.Series | pd.DataFrame = None,
            riverpumping: None | np.ndarray | pg.Input | pd.Series | pd.DataFrame = None,
            groundwaterobs: None | np.ndarray | pg.Input | pd.Series | pd.DataFrame = None,
            groundwaterpumping: None | np.ndarray | pg.Input | pd.Series | pd.DataFrame = None,
            dates: None | pd.DatetimeIndex = None,
            **kwargs
        ):
        super().__init__()

        _check_kwargs(
            kwargs,
            [
                "rainfall", "pet", "snow", "temperature", "riverobs", "riverpumping",
                "groundwaterobs", "groundwaterpumping", "dates"
            ]
        )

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

    def _construct_data(self, var, dates):
        if isinstance(var, np.ndarray):
            svar = pg.Input(var)
        elif isinstance(var, pg.Input):
            svar = var
        elif isinstance(var, pd.Series):
            svar = pg.Input(
                var.to_numpy().reshape(-1, 1),
            )
            if isinstance(var.index, pd.DatetimeIndex):
                svar.dates = var.index
        elif isinstance(var, pd.DataFrame):
            svar = pg.Input(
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

