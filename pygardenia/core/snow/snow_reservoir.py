"""This module contains the SnowReservoir class in Pygardenia.

.. codeauthor:: J.P. Vergnes, BRGM French Geological Survey.
"""

from typing import Union, Optional

from pygardenia.wrapper import CSnowReservoir

from pygardenia.core.parameter import Parameter
from pygardenia.core.snow import DegreeDayParameters, SnowCorrectionParameters
from pygardenia.core._abstract_wrapper import AbstractWrapper

from pygardenia._typing import ParameterType
from pygardenia.core._utils import _build_type, wrap_property

class SnowReservoir(AbstractWrapper):
    """Class that initiates a snow reservoir in pygardenia.
    
    Parameters
    ----------
    melting: dict or :py:class:`pygardenia.core.Parameter`, optional
    retention: dict or :py:class:`pygardenia.core.Parameter`, optional
    degree_day: dict or :py:class:`pygardenia.core.snow.DegreeDay`, optional
    snow_correction: dict or :py:class:`pygardenia.core.snow.SnowCorrection`, optional
    """

    _computed_attributes = ("melting", "retention", "degree_day", "snow_correction")
    _c_class = CSnowReservoir

    def __init__(
            self,
            melting: ParameterType = None,
            retention: ParameterType = None,
            degree_day: Optional[Union[dict, DegreeDayParameters]] = None,
            snow_correction: Optional[Union[dict, SnowCorrectionParameters]] = None,
        ) -> None: 
        self._init_c()

        if melting is not None:
            self.melting = _build_type(melting, Parameter)
        if retention is not None:
            self.retention = _build_type(retention, Parameter)
        if degree_day is not None:
            self.degree_day = _build_type(degree_day, DegreeDayParameters)
        if snow_correction is not None:
            self.snow_correction = _build_type(
                snow_correction, SnowCorrectionParameters
            )
    
    @property
    @wrap_property(Parameter)
    def melting(self) -> Parameter:
        return self._m.getMelting()

    @melting.setter
    def melting(self, v: Parameter) -> None:
        self._m.setMelting(v._m)

    @property
    @wrap_property(Parameter)
    def retention(self) -> Parameter:
        return self._m.getRetention()

    @retention.setter
    def retention(self, v: Parameter) -> None:
        self._m.setRetention(v._m)

    @property
    @wrap_property(DegreeDayParameters)
    def degree_day(self) -> DegreeDayParameters:
        return self._m.getDegreeDay()

    @degree_day.setter
    def degree_day(self, v: DegreeDayParameters) -> None:
        self._m.setDegreeDay(v._m)

    @property
    @wrap_property(SnowCorrectionParameters)
    def snow_correction(self) -> SnowCorrectionParameters:
        return self._m.getSnowCorrection()

    @snow_correction.setter
    def snow_correction(self, v: SnowCorrectionParameters) -> None:
        self._m.setSnowCorrection(v._m)