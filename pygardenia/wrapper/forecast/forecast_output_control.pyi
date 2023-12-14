from pygardenia.wrappers._base_wrapper_class import _BaseWrapperClass
import pygardenia.core as pg
import pandas as pd
import numpy as np

class ForecastOutputControl(_BaseWrapperClass):
    """
    ForecastOutputControl class.
    """
    def __init__(self) -> None:
        self.dates: pd.DatetimeIndex
        self.riverflow: np.ndarray[pg.Output]
        self.watertable: np.ndarray[pg.Output]
