"""
Spinup settings.
"""

from typing import Optional
import datetime

from pygardenia.wrapper import CSpinupSettings

from pygardenia.core._abstract_wrapper import AbstractWrapper
from pygardenia.core._utils import _get_datetime, _set_datetime

class SpinupSettings(AbstractWrapper):
    """Spinup settings.
    
    Parameters
    ----------
    cycles: `int`, optional
        Number of spinup cycles.

    starting_date: `datetime.datetime`, optional
        Starting date of a spinup cycle.

    ending_date: `datetime.datetime`, optional
        Ending date of a spinup cycle.

    Returns
    -------
    `SpinupSettings`
    """

    _computed_attributes = "cycles", "starting_date", "ending_date"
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
        """
        Starting date of a spinup cycle.

        Returns
        -------
        `datetime.datetime`
        """
        return self._m.getStartingDate()

    @starting_date.setter
    @_set_datetime
    def starting_date(self, v: datetime.datetime) -> None:
        self._m.setStartingDate(v)

    @property
    @_get_datetime
    def ending_date(self) -> datetime.datetime:
        """
        Ending date of a spinup cycle.

        Returns
        -------
        `datetime.datetime`
        """
        return self._m.getEndingDate()

    @ending_date.setter
    @_set_datetime
    def ending_date(self, v: datetime.datetime) -> None:
        self._m.setEndingDate(v)

    @property
    def cycles(self) -> int:
        """
        Number of spinup cycles.

        Returns
        -------
        `int`
        """
        return self._m.getCycles()

    @cycles.setter
    def cycles(self, v: int) -> None:
        self._m.setCycles(v)