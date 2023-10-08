from pygardenia.wrappers._base_wrapper_class import BaseWrapperClass
from typing import Optional, Union
import pygardenia as pg
import numpy as np
import pandas as pd

class InputControl(BaseWrapperClass):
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
    def __init__(
        self,
        rainfall: Union[np.ndarray, pg.Input, pd.Series, pd.DataFrame],
        pet: Union[np.ndarray, pg.Input, pd.Series, pd.DataFrame],
        snow: Optional[Union[np.ndarray, pg.Input, pd.Series, pd.DataFrame]] = None,
        temperature: Optional[Union[np.ndarray, pg.Input, pd.Series, pd.DataFrame]] = None,
        riverobs: Optional[Union[np.ndarray, pg.Input, pd.Series, pd.DataFrame]] = None,
        riverpumping: Optional[Union[np.ndarray, pg.Input, pd.Series, pd.DataFrame]] = None,
        groundwaterobs: Optional[Union[np.ndarray, pg.Input, pd.Series, pd.DataFrame]] = None,
        groundwaterpumping: Optional[Union[np.ndarray, pg.Input, pd.Series, pd.DataFrame]] = None,
        dates: Optional[pd.DatetimeIndex] = None
    ) -> None:
        self.rainfall: pg.Input
        self.pet: pg.Input
        self.snow: pg.Input
        self.temperature: pg.Input
        self.riverobs: pg.Input
        self.riverpumping: pg.Input
        self.groundwaterobs: pg.Input
        self.groundwaterpumping: pg.Input
        self.dates = pd.DatetimeIndex
        self.input_format: pg.InputFormat
        self.files: pg.Files
        self.nbasin: int
    @staticmethod
    def from_files(
        nbasin:int,
        rainfall:str = '',
        pet:str = '',
        snow:str = '',
        temperature:str = '',
        riverobs:str = '',
        riverpumping:str = '',
        groundwaterobs:str = '',
        groundwaterpumping:str = '',
        input_format:Optional[Union[dict, pg.InputFormat]] = None

    ) -> InputControl: ...
    def apply_meteo_weights(var: pg.Tree) -> None: ...