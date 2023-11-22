import numpy as np
import pandas as pd
from typing import Optional
from pygardenia.wrappers._base_wrapper_class import _BaseWrapperClass


class Input(_BaseWrapperClass):
    """
    Input class.

    :param data: 2D array.
        Number of rows corresponds to number of time steps.
        Number of columns corresponds to number of river basins.
    :param dates: Dates corresponding to the number of time steps.
        Default to None.
    """
    def __init__(
        self,
        data: np.ndarray[float, float],
        dates: Optional[pd.DatetimeIndex] = None,
        nodata: float = -2
    ) -> None:
        self.data: np.ndarray[float, float]
        self.dates: pd.DatetimeIndex
        self.nodata: float
        self.nbasin: int
        self.ntimestep: int