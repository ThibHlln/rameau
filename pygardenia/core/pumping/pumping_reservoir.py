"""This module contains the PumpingReservoir class in Pygardenia.

.. codeauthor:: J.P. Vergnes, BRGM French Geological Survey.
"""

from pygardenia.wrapper import CPumpingReservoir

from pygardenia.core.parameter import Parameter
from pygardenia.core._abstract_wrapper import AbstractWrapper

from pygardenia._typing import (
    ParameterType,
)
from pygardenia._utils import _build_type, wrap_property

class PumpingReservoir(CPumpingReservoir, AbstractWrapper):
    """Class that initiates a pumping reservoir in pygardenia.
    
    Parameters
    ----------
    coefficient: dict or :py:class:`pygardenia.core.Parameter`, optional
    halflife_fall: dict or :py:class:`pygardenia.core.Parameter`, optional
    halflife_rise: dict or :py:class:`pygardenia.core.Parameter`, optional
    """

    _computed_attributes = ("coefficient", "halflife_fall", "halflife_rise")

    def __init__(
            self,
            coefficient: ParameterType = None,
            halflife_fall: ParameterType = None,
            halflife_rise: ParameterType = None,
        ) -> None: 
        super().__init__()

        self.coefficient: Parameter
        self.halflife_fall: Parameter
        self.halflife_rise: Parameter

        if coefficient is not None:
            self.coefficient = _build_type(coefficient, Parameter)
        if halflife_fall is not None:
            self.halflife_fall = _build_type(halflife_fall, Parameter)
        if halflife_rise is not None:
            self.halflife_rise = _build_type(halflife_rise, Parameter)
    
    @property
    @wrap_property(Parameter)
    def coefficient(self):
        return self.__coefficient

    @coefficient.setter
    def coefficient(self, v):
        self.__coefficient = v

    @property
    @wrap_property(Parameter)
    def halflife_fall(self):
        return self.__halflife_fall

    @halflife_fall.setter
    def halflife_fall(self, v):
        self.__halflife_fall = v

    @property
    @wrap_property(Parameter)
    def halflife_rise(self):
        return self.__halflife_rise

    @halflife_rise.setter
    def halflife_rise(self, v):
        self.__halflife_rise = v