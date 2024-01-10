"""This module contains the SnowCorrectionParameters class in Pygardenia.

.. codeauthor:: J.P. Vergnes, BRGM French Geological Survey.
"""

from pygardenia.wrapper import CSnowCorrection

from pygardenia.core import Parameter
from pygardenia.core._abstract_wrapper import AbstractWrapper

from pygardenia._typing import ParameterType
from pygardenia.core._utils import _build_type, wrap_property

class SnowCorrectionParameters(AbstractWrapper):
    """Class that initiates a set of parameters for correcing inputs of the snow model.
    
    Parameters
    ----------
    pet: dict or :py:class:`pygardenia.core.Parameter`, optional
    rainfall: dict or :py:class:`pygardenia.core.Parameter`, optional
    temperature: dict or :py:class:`pygardenia.core.Parameter`, optional
    """

    _computed_attributes = ("pet", "temperature", "rainfall")
    _c_class = CSnowCorrection

    def __init__(
            self,
            pet: ParameterType = None,
            rainfall: ParameterType = None,
            temperature: ParameterType = None,
        ) -> None: 
        self._init_c()

        if pet is not None:
            self.pet = _build_type(pet, Parameter)
        if temperature is not None:
            self.temperature = _build_type(temperature, Parameter)
        if rainfall is not None:
            self.rainfall = _build_type(rainfall, Parameter)
    
    @property
    @wrap_property(Parameter)
    def rainfall(self) -> Parameter:
        return self._m.getRainfall()

    @rainfall.setter
    def rainfall(self, v: Parameter) -> None:
        self._m.setRainfall(v._m)

    @property
    @wrap_property(Parameter)
    def temperature(self) -> Parameter:
        return self._m.getTemperature()

    @temperature.setter
    def temperature(self, v: Parameter) -> None:
        self._m.setTemperature(v._m)

    @property
    @wrap_property(Parameter)
    def pet(self) -> Parameter:
        return self._m.getPET()

    @pet.setter
    def pet(self, v: Parameter) -> None:
        self._m.setPET(v._m)