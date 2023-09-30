from typing import Optional, Union, ClassVar
import pygardenia as pg
import numpy as np
import pandas as pd
from pydantic import BaseModel

class InputControl(BaseModel):
    """
    InputControl class.

    :param rainfall:
    :param pet:
    :param snow: Defaults to None. 
    :param temperature: Defaults to None. 
    :param riverobs: Defaults to None. 
    :param riverpumping: Defaults to None. 
    :param groundwaterobs: Defaults to None. 
    :param groundwaterpumping: Defaults to None. 
    :param dates: Defaults to None. 
    """
    rainfall: Union[np.ndarray, pg.Input, pd.Series, pd.DataFrame]
    pet: Union[np.ndarray, pg.Input, pd.Series, pd.DataFrame]
    snow: Optional[Union[np.ndarray, pg.Input, pd.Series, pd.DataFrame]] = None
    temperature: Optional[Union[np.ndarray, pg.Input, pd.Series, pd.DataFrame]] = None
    riverobs: Optional[Union[np.ndarray, pg.Input, pd.Series, pd.DataFrame]] = None
    riverpumping: Optional[Union[np.ndarray, pg.Input, pd.Series, pd.DataFrame]] = None
    groundwaterobs: Optional[Union[np.ndarray, pg.Input, pd.Series, pd.DataFrame]] = None
    groundwaterpumping: Optional[Union[np.ndarray, pg.Input, pd.Series, pd.DataFrame]] = None
    dates: Optional[pd.DatetimeIndex] = None
    input_format: Optional[Union[dict, pg.InputFormat]] = None
    def from_files(*args, **kwargs) -> InputControl: ...
    def apply_meteo_weights(var: pg.Tree) -> None: ...