"""This module contains the ForecastSettings class in Pygardenia.

.. codeauthor:: J.P. Vergnes, BRGM French Geological Survey.
"""

from typing import Union, Optional, Literal
import datetime

from pygardenia.wrapper import CForecastSettings

from pygardenia.core._abstract_wrapper import AbstractWrapper
from pygardenia.core._utils import _check_literal, _set_datetime, _get_datetime

class ForecastSettings(AbstractWrapper):
    """Class that initiates forecast settings in pygardenia.
    
    Parameters
    ----------
    emission_date: datetime.datetime, optional
    scope: datetime.timedelta, optional
    year_members: list, optional
    correction: str, optional
    pumping_date: datetime.datetime, optional
    quantiles_output: bool, optional
    quantiles: list, optional
    norain: bool, optional
    """

    _computed_attributes = (
        "emission_date", "scope", "year_members", "correction", "pumping_date",
        "quantiles_output", "quantiles", "norain"
    )
    _c_class = CForecastSettings

    def __init__(
            self,
            emission_date: Optional[datetime.datetime] = None,
            scope: Union[int, float] = datetime.timedelta(1),
            year_members: Optional[list[int]] = None,
            correction: Optional[Literal["no", "halflife"]] = None,
            pumping_date: Optional[datetime.datetime] = None,
            quantiles_output: bool = False,
            quantiles: Optional[list[int]] = [10, 20, 50, 80, 90],
            norain: bool = False
        ) -> None: 
        self._init_c()

        if emission_date is not None:
            self.emission_date = emission_date
        else:
            self.emission_date = datetime.datetime(9999, 12, 31)

        if pumping_date is not None:
            self.pumping_date = pumping_date
        else:
            self.pumping_date = datetime.datetime(9999, 12, 31)

        self.scope = scope

        if correction is None:
            correction = "no"
        _check_literal(
            correction, ["no", "halflife"]
        )
        self.correction = correction

        if year_members is not None:
            if isinstance(year_members, list):
                self.year_members = year_members
            else:
                raise TypeError(f"Type {type(year_members)} not allowed.")

        self.quantiles_output = quantiles_output

        if isinstance(quantiles, list):
            self.quantiles = quantiles
        else:
            raise TypeError(f"Type {type(quantiles)} not allowed.")
        
        self.norain = norain

    @property
    @_get_datetime
    def emission_date(self) -> datetime.datetime:
        return self._m.getEmissionDate()

    @emission_date.setter
    @_set_datetime
    def emission_date(self, v: datetime.datetime) -> None:
        self._m.setEmissionDate(v)

    @property
    @_get_datetime
    def pumping_date(self) -> datetime.datetime:
        return self._m.getPumpingDate()

    @pumping_date.setter
    @_set_datetime
    def pumping_date(self, v: datetime.datetime) -> None:
        self._m.setPumpingDate(v)

    @property
    def scope(self) -> datetime.timedelta:
        return self._m.getScope()

    @scope.setter
    def scope(self, v: datetime.timedelta) -> None:
        self._m.setScope(v)

    @property
    def year_members(self) -> list[int]:
        return self._m.getYearMembers()

    @year_members.setter
    def year_members(self, v) -> None:
        if v:
            self._m.setYearMembers(v)

    @property
    def quantiles(self) -> list[float]:
        return self._m.getQuantiles()

    @quantiles.setter
    def quantiles(self, v) -> None:
        if v:
            self._m.setQuantiles(v)

    @property
    def quantiles_output(self) -> bool:
        return self._m.getQuantilesOutput()

    @quantiles_output.setter
    def quantiles_output(self, v) -> None:
        self._m.setQuantilesOutput(v)

    @property
    def norain(self) -> bool:
        return self._m.getNoRain()

    @norain.setter
    def norain(self, v) -> None:
        self._m.setNoRain(v)

    @property
    def correction(self) -> str:
        return self._m.getCorrection()

    @correction.setter
    def correction(self, v) -> None:
        self._m.setCorrection(v)