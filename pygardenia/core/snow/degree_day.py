"""This module contains the DegreeDayParameters class in Pygardenia.

.. codeauthor:: J.P. Vergnes, BRGM French Geological Survey.
"""

from pygardenia.wrapper import CDegreeDay

from pygardenia.core import Parameter
from pygardenia.core._abstract_wrapper import AbstractWrapper

from pygardenia._typing import ParameterType
from pygardenia._utils import _build_type, wrap_property

class DegreeDayParameters(CDegreeDay, AbstractWrapper):
    """Class that initiates a set of parameters for the degree-day snow model.
    
    Parameters
    ----------
    coefficient: dict or :py:class:`pygardenia.core.Parameter`, optional
    temperature: dict or :py:class:`pygardenia.core.Parameter`, optional
    
    Examples
    --------

    >>> temperature = pg.Parameter(value=0.2)
    >>> coefficient = dict(value=2)
    >>> corrections = pg.snow.DegreeDayParameters(temperature=temperature, coefficient=coefficient)
    """

    _computed_attributes = ("coefficient", "temperature")

    def __init__(
            self,
            coefficient: ParameterType = None,
            temperature: ParameterType = None,
        ) -> None: 
        super().__init__()

        self.coefficient: Parameter
        self.temperature: Parameter

        if coefficient is not None:
            self.coefficient = _build_type(coefficient, Parameter)
        if temperature is not None:
            self.temperature = _build_type(temperature, Parameter)
    
    @property
    @wrap_property(Parameter)
    def coefficient(self):
        return self.__coefficient

    @coefficient.setter
    def coefficient(self, v):
        self.__coefficient = v

    @property
    @wrap_property(Parameter)
    def temperature(self):
        return self.__temperature

    @temperature.setter
    def temperature(self, v):
        self.__temperature = v