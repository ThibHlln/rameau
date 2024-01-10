"""This module contains the Input class in Pygardenia.

.. codeauthor:: J.P. Vergnes, BRGM French Geological Survey.
"""

from typing import Optional

import numpy as np
import pandas as pd

from pygardenia.wrapper import CInput, CDatetime_f
from pygardenia.core._abstract_wrapper import AbstractWrapper
from pygardenia.core._utils import _set_datetime, _get_datetime

class Input(AbstractWrapper):
    """Class that initiates an Input in pygardenia.
    
    Parameters
    ----------
    data: np.ndarray.
    dates: :py:class:`pandas.DatetimeIndex`, optional.
    nodata: int, optional.
    """

    _computed_attributes = ("data", "dates", "nodata")
    _c_class = CInput

    def __init__(
            self,
            data: np.ndarray[float, float],
            dates: Optional[pd.DatetimeIndex] = None,
            nodata: int = -9999.
        ) -> None: 
        self._init_c()

        self.nodata = int(nodata)
        self.data = data

        ntimestep = data.shape[0]
        if dates is None:
            dates = pd.date_range(
                "1900-1-1", periods=ntimestep, freq="D"
            )
        else:
            if not isinstance(dates, pd.DatetimeIndex):
                raise TypeError(f"Type {type(dates)} not allowed.")

        if dates.shape[0] != ntimestep:
            raise ValueError("Incoherent shapes between dates and data.")

        self.dates = dates
    
    @property
    def nodata(self) -> int:
        return self._m.getNodata()

    @nodata.setter
    def nodata(self, v: int) -> None:
        self._m.setNodata(v)

    @property
    def dates(self) -> pd.DatetimeIndex:
        dates = []
        for date_f in self._m.getDates():
            dates.append(self._get_date(date_f.getDatetime()))
        return pd.DatetimeIndex(dates)
    
    @_get_datetime
    def _get_date(self, date):
        return date

    @dates.setter
    def dates(self, v: pd.DatetimeIndex) -> None:
        dates = []
        for date in v.to_pydatetime():
            a = CDatetime_f()
            a.setDatetime(self._set_dict_date(date))
            dates.append(a)
        self._m.setDates(dates)

    def _set_dict_date(self, v):
        return {
            "year":v.year, "month":v.month, "day":v.day,
            "hour":v.hour, "minute":v.minute, "second":v.second
        }

    @property
    def data(self) -> np.ndarray:
        return self._m.getData()

    @data.setter
    def data(self, v: np.ndarray) -> None:
        v = np.where(np.isnan(v), self.nodata, v)
        self._m.setData(np.asfortranarray(v))
