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

    def __init__(
            self,
            melting: ParameterType = None,
            retention: ParameterType = None,
            degree_day: Optional[Union[dict, DegreeDayParameters]] = None,
            snow_correction: Optional[Union[dict, SnowCorrectionParameters]] = None,
        ) -> None: 
        self._m = CSnowReservoir()

        self.meltign: Parameter
        self.retention: Parameter
        self.degree_day: DegreeDayParameters
        self.snow_correction: SnowCorrectionParameters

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
    def melting(self):
        return self._m.melting

    @melting.setter
    def melting(self, v: Parameter):
        self._m.melting = v._m

    @property
    @wrap_property(Parameter)
    def retention(self):
        return self._m.retention

    @retention.setter
    def retention(self, v: Parameter):
        self._m.retention = v._m

    @property
    @wrap_property(DegreeDayParameters)
    def degree_day(self):
        return self._m.degree_day

    @degree_day.setter
    def degree_day(self, v: DegreeDayParameters):
        self._m.degree_day = v._m

    @property
    @wrap_property(SnowCorrectionParameters)
    def snow_correction(self):
        return self._m.snow_correction

    @snow_correction.setter
    def snow_correction(self, v: SnowCorrectionParameters):
        self._m.snow_correction = v._m