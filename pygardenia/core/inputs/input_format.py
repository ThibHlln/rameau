"""
Input format
------------
"""
import datetime

from pygardenia.wrapper import CInputFormat

from pygardenia.core._abstract_wrapper import AbstractWrapper
from pygardenia.core._utils import _set_datetime, _get_datetime

class InputFormat(AbstractWrapper):
    """
    Input format.
    
    Parameters
    ----------
    meteo_files: bool, optional
        Switch the text file format of the meteo input data. If true, a given
        meteorological input data (e.g. rainfall) is separated into multiple
        data text files. If false, the data are in the same csv file. Default to
        False.

    starting_date: datetime.datetime, optional
        Starting date of the input data text files. Only used if the text files
        do not provide dates in the first column. This parameter set the date of
        the first data record (first row of the file). Default to
        1900-01-01.

    time_step: datetime.timedelta, optional
        Frequency of the input data text files. Only used if the text files do
        not provide dates in the first column. Associated to the `starting_date`
        parameter, it allows to set the dates of all the rows of the input
        files. Default to one day.
    
    Returns
    -------
    `InputFormat`
    """

    _computed_attributes = "meteo_files", "starting_date", "time_step"
    _c_class = CInputFormat

    def __init__(
            self,
            meteo_files: bool = False,
            starting_date: datetime.datetime = datetime.datetime(1900, 1, 1),
            time_step: datetime.timedelta = datetime.timedelta(days=1)
        ) -> None: 
        self._init_c()

        self.meteo_files = meteo_files
        self.starting_date = starting_date
        self.time_step = time_step

    @property
    @_get_datetime
    def starting_date(self) -> datetime.datetime:
        """Starting date of the input data text files.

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
    def time_step(self) -> datetime.timedelta:
        """Time step of the input data text files.

        Returns
        -------
        `datetime.timedelta`
        """
        return self._m.getTimeStep()

    @time_step.setter
    def time_step(self, v: datetime.timedelta) -> None:
        self._m.setTimeStep(v)

    @property
    def meteo_files(self) -> bool:
        """
        Switch the text file format of the meteo input data.

        Returns
        -------
        `bool`
        """
        return self._m.getMeteoFiles()

    @meteo_files.setter
    def meteo_files(self, v) -> None:
        self._m.setMeteoFiles(v)