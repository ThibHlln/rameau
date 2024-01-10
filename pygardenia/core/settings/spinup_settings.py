"""This module contains the SpinupSettings class in Pygardenia.

.. codeauthor:: J.P. Vergnes, BRGM French Geological Survey.
"""

from typing import Optional
import datetime
import numpy as np

from pygardenia.wrapper import CSpinupSettings

from pygardenia.core._abstract_wrapper import AbstractWrapper
from pygardenia.core._utils import _get_datetime, _set_datetime

class SpinupSettings(AbstractWrapper):
    """Class that initiates optimization settings in pygardenia.
    
    Parameters
    ----------
    cycles: int, optional
    starting_date: datetime.datetime, optional
    ending_date: datetime.datetime, optional
    """

    _computed_attributes = ("cycles", "starting_date", "ending_date")
    _c_class = CSpinupSettings

    def __init__(
            self,
            cycles: int = 0,
            starting_date: Optional[datetime.datetime] = None,
            ending_date: Optional[datetime.datetime] = None
        ) -> None: 
        self._init_c()

        self.cycles = cycles

        if starting_date is not None:
            self.starting_date = starting_date
        else:
            self.starting_date = datetime.datetime(9999, 12, 31)

        if ending_date is not None:
            self.ending_date = ending_date
        else:
            self.ending_date = datetime.datetime(9999, 12, 31)

    @property
    @_get_datetime
    def starting_date(self) -> datetime.datetime:
        return self._m.getStartingDate()

    @starting_date.setter
    @_set_datetime
    def starting_date(self, v: datetime.datetime) -> None:
        self._m.setStartingDate(v)

    @property
    @_get_datetime
    def ending_date(self) -> datetime.datetime:
        return self._m.getEndingDate()

    @ending_date.setter
    @_set_datetime
    def ending_date(self, v: datetime.datetime) -> None:
        self._m.setEndingDate(v)

    @property
    def cycles(self) -> int:
        return self._m.getCycles()

    @cycles.setter
    def cycles(self, v: int) -> None:
        self._m.setCycles(v)