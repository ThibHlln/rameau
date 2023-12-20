"""This module contains the SnowCorrectionParameters class in Pygardenia.

.. codeauthor:: J.P. Vergnes, BRGM French Geological Survey.
"""

from pygardenia.wrapper import CSnowCorrection

from pygardenia.core import Parameter
from pygardenia.core._abstract_wrapper import AbstractWrapper

from pygardenia._typing import ParameterType
from pygardenia._utils import _build_type, wrap_property

class SnowCorrectionParameters(CSnowCorrection, AbstractWrapper):
    """Class that initiates a set of parameters for correcing inputs of the snow model.
    
    Parameters
    ----------
    pet: dict or :py:class:`pygardenia.core.Parameter`, optional
    rainfall: dict or :py:class:`pygardenia.core.Parameter`, optional
    temperature: dict or :py:class:`pygardenia.core.Parameter`, optional
    """

    _computed_attributes = ("pet", "temperature", "rainfall")

    def __init__(
            self,
            pet: ParameterType = None,
            rainfall: ParameterType = None,
            temperature: ParameterType = None,
        ) -> None: 
        super().__init__()

        self.rainfall: Parameter
        self.pet: Parameter
        self.temperature: Parameter

        if pet is not None:
            self.pet = _build_type(pet, Parameter)
        if temperature is not None:
            self.temperature = _build_type(temperature, Parameter)
        if rainfall is not None:
            self.rainfall = _build_type(rainfall, Parameter)
    
    @property
    @wrap_property(Parameter)
    def rainfall(self):
        return self.__rainfall

    @rainfall.setter
    def rainfall(self, v):
        self.__rainfall = v

    @property
    @wrap_property(Parameter)
    def temperature(self):
        return self.__temperature

    @temperature.setter
    def temperature(self, v):
        self.__temperature = v

    @property
    @wrap_property(Parameter)
    def pet(self):
        return self.__pet

    @pet.setter
    def pet(self, v):
        self.__pet = v