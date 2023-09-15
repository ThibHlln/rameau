from typing import Optional, TypeVar
import pygardenia as pg
import numpy as np
import pandas as pd

T = TypeVar("T", np.ndarray, pg.Input, pd.Series, pd.DataFrame)

class InputControl:
    """
    InputControl class.

    :param rainfall:  Defaults to None. 
    :param pet:  Defaults to None. 
    :param snow:  Defaults to None. 
    :param temperature:  Defaults to None. 
    :param riverobs:  Defaults to None. 
    :param riverpumping:  Defaults to None. 
    :param groundwaterobs:  Defaults to None. 
    :param groundwaterpumping:  Defaults to None. 
    :param dates:  Defaults to None. 
    """
    def __init__(
            self,
            rainfall: T,
            pet: T,
            snow: Optional(T) = None,
            temperature: Optional(T) = None,
            riverobs: Optional(T) = None,
            riverpumping: Optional(T) = None,
            groundwaterobs: Optional(T) = None,
            groundwaterpumping: Optional(T) = None,
            dates: Optional(pd.DatetimeIndex) = None,
        ) -> None:
        self.rainfall: pg.Input
        self.pet: pg.Input
        self.snow: pg.Input
        self.temperature: pg.Input
        self.riverobs: pg.Input
        self.riverpumping: pg.Input
        self.groundwaterobs: pg.Input
        self.groundwaterpumping: pg.Input
        self.dates: pd.DatetimeIndex
    