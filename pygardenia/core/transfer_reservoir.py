"""This module contains the TransferReservoir class in Pygardenia.

.. codeauthor:: J.P. Vergnes, BRGM French Geological Survey.
"""

from typing import Union, Optional

from pygardenia.wrapper import CTransferReservoir

from pygardenia.core.parameter import Parameter
from pygardenia.core import OverflowParameters
from pygardenia.core._abstract_wrapper import AbstractWrapper

from pygardenia._typing import ParameterType
from pygardenia.core._utils import _build_type, wrap_property

class TransferReservoir(AbstractWrapper):
    """Class that initiates a transfer reservoir in pygardenia.
    
    Parameters
    ----------
    halflife: dict or :py:class:`pygardenia.core.Parameter`, optional
    runsee: dict or :py:class:`pygardenia.core.Parameter`, optional
    overflow: dict or :py:class:`pygardenia.core.OverflowParameters`, optional
    """

    _computed_attributes = ("halflife", "runsee", "overflow")

    def __init__(
            self,
            halflife: ParameterType = None,
            runsee: ParameterType = None,
            overflow: Optional[Union[dict, OverflowParameters]] = None,
        ) -> None: 
        self._m = CTransferReservoir()

        self.halflife: Parameter
        self.runsee: Parameter
        self.overflow: OverflowParameters

        if halflife is not None:
            self.halflife = _build_type(halflife, Parameter)
        if runsee is not None:
            self.runsee = _build_type(runsee, Parameter)
        if overflow is not None:
            self.overflow = _build_type(overflow, OverflowParameters)
    
    @property
    @wrap_property(Parameter)
    def halflife(self):
        return self._m.halflife

    @halflife.setter
    def halflife(self, v: Parameter):
        self._m.halflife = v._m

    @property
    @wrap_property(Parameter)
    def runsee(self):
        return self._m.runsee

    @runsee.setter
    def runsee(self, v: Parameter):
        self._m.runsee = v._m

    @property
    @wrap_property(OverflowParameters)
    def overflow(self):
        return self._m.overflow

    @overflow.setter
    def overflow(self, v):
        self._m.overflow = v._m