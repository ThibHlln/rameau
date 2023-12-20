"""This module contains the SnowReservoir class in Pygardenia.

.. codeauthor:: J.P. Vergnes, BRGM French Geological Survey.
"""

from typing import Union, Optional

from pygardenia.wrapper import CSnowReservoir

from pygardenia.core.parameter import Parameter
from pygardenia.core.snow import DegreeDayParameters, SnowCorrectionParameters
from pygardenia.core._abstract_wrapper import AbstractWrapper

from pygardenia._typing import (
    ParameterType,
)
from pygardenia._utils import _build_type, wrap_property

class SnowReservoir(CSnowReservoir, AbstractWrapper):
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
        super().__init__()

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
        return self.__melting

    @melting.setter
    def melting(self, v):
        self.__melting = v

    @property
    @wrap_property(Parameter)
    def retention(self):
        return self.__retention

    @retention.setter
    def retention(self, v):
        self.__retention = v

    @property
    @wrap_property(DegreeDayParameters)
    def degree_day(self):
        return self.__degree_day

    @degree_day.setter
    def degree_day(self, v):
        self.__degree_day = v

    @property
    @wrap_property(SnowCorrectionParameters)
    def snow_correction(self):
        return self.__snow_correction

    @snow_correction.setter
    def snow_correction(self, v):
        self.__snow_correction = v