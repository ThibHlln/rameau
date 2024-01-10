"""This module contains the OverflowParameters class in Pygardenia.

.. codeauthor:: J.P. Vergnes, BRGM French Geological Survey.
"""

from typing import Literal

from pygardenia.wrapper import COverflow

from pygardenia.core import Parameter
from pygardenia.core._abstract_wrapper import AbstractWrapper

from pygardenia._typing import ParameterType
from pygardenia.core._utils import _build_type, wrap_property, _check_literal

class OverflowParameters(AbstractWrapper):
    """Class that initiates a set of overflow parameters.
    
    Parameters
    ----------
    halflife: dict or :py:class:`pygardenia.core.Parameter`, optional
    threshold: dict or :py:class:`pygardenia.core.Parameter`, optional
    loss: str, optional
    """

    _computed_attributes = ("halflife", "threshold", "loss")
    _c_class = COverflow

    def __init__(
        self,
        halflife: ParameterType = None,
        threshold: ParameterType = None,
        loss: Literal['no', 'groundwater', 'loss'] = 'no',
    ) -> None: 
        self._init_c()

        if halflife is not None:
            self.halflife = _build_type(halflife, Parameter)
        if threshold is not None:
            self.threshold = _build_type(threshold, Parameter)
        
        _check_literal(loss, ["no", "groundwater", "loss"])
        self.loss = loss
    
    @property
    @wrap_property(Parameter)
    def halflife(self) -> Parameter:
        return self._m.getHalflife()

    @halflife.setter
    def halflife(self, v: Parameter) -> None:
        self._m.setHalflife(v._m)

    @property
    @wrap_property(Parameter)
    def threshold(self) -> Parameter:
        return self._m.getThreshold()

    @threshold.setter
    def threshold(self, v: Parameter) -> None:
        self._m.setThreshold(v._m)

    @property
    def loss(self) -> str:
        return self._m.getLoss()

    @loss.setter
    def loss(self, v: str) -> None:
        self._m.setLoss(v)