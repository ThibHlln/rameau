"""
Pumping reservoir.
"""

from pygardenia.wrapper import CPumpingReservoir

from pygardenia.core.parameter import Parameter
from pygardenia.core._abstract_wrapper import AbstractWrapper

from pygardenia._typing import ParameterType
from pygardenia.core._utils import _build_parameter, wrap_property

class PumpingReservoir(AbstractWrapper):
    """
    Pumping reservoir.
    
    Parameters
    ----------
    coefficient: dict or `Parameter`, optional

    halflife_fall: dict or `Parameter`, optional
    
    halflife_rise: dict or `Parameter`, optional
    """

    _computed_attributes = "coefficient", "halflife_fall", "halflife_rise"
    _c_class = CPumpingReservoir

    def __init__(
            self,
            coefficient: ParameterType = None,
            halflife_fall: ParameterType = None,
            halflife_rise: ParameterType = None,
        ) -> None: 
        self._init_c()

        if coefficient is not None:
            self.coefficient = _build_parameter(coefficient)
        if halflife_fall is not None:
            self.halflife_fall = _build_parameter(halflife_fall)
        if halflife_rise is not None:
            self.halflife_rise = _build_parameter(halflife_rise)
    
    @property
    @wrap_property(Parameter)
    def coefficient(self) -> Parameter:
        return self._m.getCoefficient()

    @coefficient.setter
    def coefficient(self, v: Parameter) -> None:
        self._m.setCoefficient(v._m)

    @property
    @wrap_property(Parameter)
    def halflife_fall(self) -> Parameter:
        return self._m.getHalflifeFall()

    @halflife_fall.setter
    def halflife_fall(self, v: Parameter) -> None:
        self._m.setHalflifeFall(v._m)

    @property
    @wrap_property(Parameter)
    def halflife_rise(self) -> Parameter:
        return self._m.getHalflifeRise()

    @halflife_rise.setter
    def halflife_rise(self, v: Parameter) -> None:
        self._m.setHalflifeRise(v._m)