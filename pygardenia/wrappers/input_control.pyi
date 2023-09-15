from typing import Optional, Union
import pygardenia as pg
import numpy as np
import pandas as pd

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
    rainfall: pg.Input
    pet: pg.Input
    snow: pg.Input
    temperature: pg.Input
    riverobs: pg.Input
    riverpumping: pg.Input
    groundwaterobs: pg.Input
    groundwaterpumping: pg.Input
    dates: pd.DatetimeIndex
    def __init__(
            self,
            rainfall: Union(np.ndarray, pg.Input, pd.Series, pd.DataFrame),
            pet: Union(np.ndarray, pg.Input, pd.Series, pd.DataFrame),
            snow: Optional(np.ndarray, pg.Input, pd.Series, pd.DataFrame) = None,
            temperature: Optional(np.ndarray, pg.Input, pd.Series, pd.DataFrame) = None,
            riverobs: Optional(np.ndarray, pg.Input, pd.Series, pd.DataFrame) = None,
            riverpumping: Optional(np.ndarray, pg.Input, pd.Series, pd.DataFrame) = None,
            groundwaterobs: Optional(np.ndarray, pg.Input, pd.Series, pd.DataFrame) = None,
            groundwaterpumping: Optional(np.ndarray, pg.Input, pd.Series, pd.DataFrame) = None,
            dates: Optional(pd.DatetimeIndex) = None,
        ) -> None: ...