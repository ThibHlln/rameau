"""
Degree day model parameters.
"""

from pygardenia.wrapper import CDegreeDay

from pygardenia.core import Parameter
from pygardenia.core._abstract_wrapper import AbstractWrapper

from pygardenia._typing import ParameterType
from pygardenia.core._utils import _build_type, wrap_property

class DegreeDayParameters(AbstractWrapper):
    """Degree day model parameters.
    
    Parameters
    ----------
    coefficient : `dict` or `Parameter`, optional
        Amount of melt that occurs per positive degree day
        (:math:`\mathrm{mm.°C^{-1}.day^{-1}})`

    temperature : `dict` or `Parameter`, optional
        Threshold temperature above which all rainfall is assumed to fall
        as snow (°C)

    Returns
    -------
    `DegreeDayParameters`

    Examples
    --------
    >>> temperature = pg.Parameter(value=0.2)
    >>> coefficient = dict(value=2)
    >>> corrections = pg.snow.DegreeDayParameters(
    ...     temperature=temperature, coefficient=coefficient
    ... )
    >>> corrections.coefficient.value
    2.0
    """

    _computed_attributes = "coefficient", "temperature"
    _c_class = CDegreeDay

    def __init__(
            self,
            coefficient: ParameterType = None,
            temperature: ParameterType = None,
        ) -> None: 
        self._init_c()

        if coefficient is not None:
            self.coefficient = _build_type(coefficient, Parameter)
        if temperature is not None:
            self.temperature = _build_type(temperature, Parameter)
    
    @property
    @wrap_property(Parameter)
    def coefficient(self) -> Parameter:
        """Amount of melt that occurs per positive degree day
        (:math:`\mathrm{mm.°C^{-1}.day^{-1}})`.

        Returns
        -------
        `Parameter`
        """
        return self._m.getCoefficient()

    @coefficient.setter
    def coefficient(self, v: Parameter) -> None:
        self._m.setCoefficient(v._m)

    @property
    @wrap_property(Parameter)
    def temperature(self) -> Parameter:
        """Threshold temperature above which all rainfall is assumed to fall
        as snow (°C).

        Returns
        -------
        `Parameter`
        """
        return self._m.getTemperature()

    @temperature.setter
    def temperature(self, v: Parameter) -> None:
        self._m.setTemperature(v._m)