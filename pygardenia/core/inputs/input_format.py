"""This module contains the InputFormat class in Pygardenia.

.. codeauthor:: J.P. Vergnes, BRGM French Geological Survey.
"""
import datetime

from pygardenia.wrapper import CInputFormat

from pygardenia.core._abstract_wrapper import AbstractWrapper
from pygardenia.core._utils import _set_datetime, _get_datetime

class InputFormat(AbstractWrapper):
    """Class that initiates forecast settings in pygardenia.
    
    Parameters
    ----------
    meteo_files: bool, optional
    starting_date: datetime.datetime, optional
    time_step: datetime.timedelta, optional
    """

    _computed_attributes = ("meteo_files", "starting_date", "time_step")
    _c_class = CInputFormat

    def __init__(
            self,
            meteo_files: bool = False,
            starting_date: datetime.datetime = None,
            time_step: datetime.timedelta = datetime.timedelta(days=1)
        ) -> None: 
        self._init_c()

        self.meteo_files = meteo_files
        if starting_date is not None:
            self.starting_date = starting_date
        else:
            self.starting_date = datetime.datetime(9999, 12, 31)
        self.time_step = time_step

    @property
    @_get_datetime
    def starting_date(self) -> datetime.datetime:
        return self._m.getStartingDate()

    @starting_date.setter
    @_set_datetime
    def starting_date(self, v: datetime.datetime) -> None:
        self._m.setStartingDate(v)

    @property
    def time_step(self) -> datetime.timedelta:
        return self._m.getTimeStep()

    @time_step.setter
    def time_step(self, v: datetime.timedelta) -> None:
        self._m.setTimeStep(v)

    @property
    def meteo_files(self) -> bool:
        return self._m.getMeteoFiles()

    @meteo_files.setter
    def meteo_files(self, v) -> None:
        self._m.setMeteoFiles(v)