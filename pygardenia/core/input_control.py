import pandas as pd
import numpy as np
import pygardenia as pg
import pygardenia.wrappers.input_control as winput

class InputControl(winput.InputControl):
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

        self._construct_data(rainfall, "rainfall", dates)

        self._construct_data(pet, "pet", dates)
        self._check_timesteps(self.pet)

        if snow is not None:
            self._construct_data(snow, "snow", dates)
            self._check_timesteps(self.snow)

        if temperature is not None:
            self._construct_data(temperature, "temperature", dates)
            self._check_timesteps(self.temperature)

        if riverobs is not None:
            self._construct_data(riverobs, "riverobs", dates)
            self._check_timesteps(self.riverobs)

        if groundwaterobs is not None:
            self._construct_data(groundwaterobs, "groundwaterobs", dates)
            self._check_timesteps(self.groundwaterobs)

        if riverpumping is not None:
            self._construct_data(riverpumping, "riverpumping", dates)
            self._check_timesteps(self.riverpumping)

        if groundwaterpumping is not None:
            self._construct_data(groundwaterpumping, "groundwaterpumping", dates)
            self._check_timesteps(self.groundwaterpumping)

    def _construct_data(self, var, name, dates):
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
        setattr(self, name, svar)

