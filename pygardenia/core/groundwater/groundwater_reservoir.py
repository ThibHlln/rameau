"""This module contains the GroundwaterReservoir class in Pygardenia.

.. codeauthor:: J.P. Vergnes, BRGM French Geological Survey.
"""

from typing import Union, Optional

from pygardenia.wrapper import CGroundwaterReservoir

from pygardenia.core.parameter import Parameter
from pygardenia.core import OverflowParameters
from pygardenia.core._abstract_wrapper import AbstractWrapper

from pygardenia._typing import ParameterType
from pygardenia.core._utils import _build_type, wrap_property

class GroundwaterReservoir(AbstractWrapper):
    """Class that initiates a groundwater reservoir in pygardenia.
    
    Parameters
    ----------
    halflife_baseflow: dict or :py:class:`pygardenia.core.Parameter`, optional
    halflife_drainage: dict or :py:class:`pygardenia.core.Parameter`, optional
    exchanges: dict or :py:class:`pygardenia.core.Parameter`, optional
    overflow: dict or :py:class:`pygardenia.core.OverflowParameters`, optional
    """

    _computed_attributes = (
        "halflife_baseflow", "halflife_drainage", "exchanges", "overflow"
    )
    _c_class = CGroundwaterReservoir

    def __init__(
            self,
            halflife_baseflow: ParameterType = None,
            halflife_drainage: ParameterType = None,
            exchanges: ParameterType = None,
            overflow: Optional[Union[dict, OverflowParameters]] = None,
        ) -> None: 
        self._init_c()

        if halflife_baseflow is not None:
            self.halflife_baseflow = _build_type(halflife_baseflow, Parameter)
        if halflife_drainage is not None:
            self.halflife_drainage = _build_type(halflife_drainage, Parameter)
        if exchanges is not None:
            self.exchanges = _build_type(exchanges, Parameter)
        if overflow is not None:
            self.overflow = _build_type(overflow, OverflowParameters)
    
    @property
    @wrap_property(Parameter)
    def halflife_baseflow(self) -> Parameter:
        return self._m.getHalflifeBaseflow()

    @halflife_baseflow.setter
    def halflife_baseflow(self, v: Parameter) -> None:
        self._m.setHalflifeBaseflow(v._m)

    @property
    @wrap_property(Parameter)
    def halflife_drainage(self) -> Parameter:
        return self._m.getHalflifeDrainage()

    @halflife_drainage.setter
    def halflife_drainage(self, v: Parameter) -> None:
        self._m.setHalflifeDrainage(v._m)

    @property
    @wrap_property(Parameter)
    def exchanges(self) -> Parameter:
        return self._m.getExchanges()

    @exchanges.setter
    def exchanges(self, v: Parameter) -> None:
        self._m.setExchanges(v._m)

    @property
    @wrap_property(OverflowParameters)
    def overflow(self) -> OverflowParameters:
        return self._m.getOverflow()

    @overflow.setter
    def overflow(self, v: OverflowParameters) -> None:
        self._m.setOverflow(v._m)