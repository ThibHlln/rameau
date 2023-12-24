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

    def __init__(
            self,
            halflife: ParameterType = None,
            threshold: ParameterType = None,
            loss: Literal['no', 'groundwater', 'loss'] = 'no',
        ) -> None: 

        self._m = COverflow()

        self.halflife: Parameter
        self.threshold: Parameter

        if halflife is not None:
            self.halflife = _build_type(halflife, Parameter)
        if threshold is not None:
            self.threshold = _build_type(threshold, Parameter)
        
        _check_literal(loss, ["no", "groundwater", "loss"])
        self.loss = loss
    
    @property
    @wrap_property(Parameter)
    def halflife(self):
        return self._m.halflife

    @halflife.setter
    def halflife(self, v: Parameter):
        self._m.halflife = v._m

    @property
    @wrap_property(Parameter)
    def threshold(self):
        return self._m.threshold

    @threshold.setter
    def threshold(self, v: Parameter):
        self._m.threshold = v._m

    @property
    def loss(self):
        return self._m.loss

    @loss.setter
    def loss(self, v: str):
        self._m.loss = v