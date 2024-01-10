"""This module contains the SimulationSettings class in Pygardenia.

.. codeauthor:: J.P. Vergnes, BRGM French Geological Survey.
"""

from typing import Optional, Union
import datetime

from pygardenia.wrapper import CSimulationSettings

from pygardenia.core._abstract_wrapper import AbstractWrapper
from pygardenia.core._utils import _build_type, wrap_property, _get_datetime, _set_datetime
from pygardenia.core.settings import SpinupSettings

class SimulationSettings(AbstractWrapper):
    """Class that initiates simulation settings in pygardenia.
    
    Parameters
    ----------
    name: int, optional
    starting_date: datetime.datetime, optional
    spinup_settings: dict or :py:class:`pygardenia.core.settings.SpinupSettings`, optional
    """

    _computed_attributes = "name", "starting_date", "spinup_settings"
    _c_class = CSimulationSettings

    def __init__(
            self,
            name: str = 'simulation',
            starting_date: Optional[datetime.datetime] = None,
            spinup_settings: Optional[Union[dict, SpinupSettings]] = None,
        ) -> None: 
        self._init_c()

        self.name = name

        if starting_date is not None:
            self.starting_date = starting_date
        else:
            self.starting_date = datetime.datetime(9999, 12, 31)
        
        if spinup_settings is not None:
            self.spinup_settings = _build_type(spinup_settings, SpinupSettings)
        else:
            self.spinup_settings = SpinupSettings()

    @property
    @_get_datetime
    def starting_date(self) -> datetime.datetime:
        return self._m.getStartingDate()

    @starting_date.setter
    @_set_datetime
    def starting_date(self, v: datetime.datetime) -> None:
        self._m.setStartingDate(v)

    @property
    def name(self) -> str:
        return self._m.getName()

    @name.setter
    def name(self, v: str) -> None:
        self._m.setName(v)

    @property
    @wrap_property(SpinupSettings)
    def spinup_settings(self) -> SpinupSettings:
        return self._m.getSpinupSettings()

    @spinup_settings.setter
    def spinup_settings(self, v: SpinupSettings) -> None:
        self._m.setSpinupSettings(v._m)