"""This module contains the ThornthwaiteReservoir class in Pygardenia.

.. codeauthor:: J.P. Vergnes, BRGM French Geological Survey.
"""

from pygardenia.wrapper import CThornthwaiteReservoir

from pygardenia.core import Parameter
from pygardenia.core._abstract_wrapper import AbstractWrapper

from pygardenia._typing import ParameterType
from pygardenia._utils import _build_type, wrap_property

class ThornthwaiteReservoir(CThornthwaiteReservoir, AbstractWrapper):
    """Class that initiates a thornthwaite reservoir in pygardenia.
    
    Parameters
    ----------
    capacity: dict or :py:class:`pygardenia.core.Parameter`, optional
    """

    _computed_attributes = ("capacity",)

    def __init__(
            self,
            capacity: ParameterType = None,
        ) -> None: 
        super().__init__()

        self.capacity: Parameter

        if capacity is not None:
            self.capacity = _build_type(capacity, Parameter)
    
    @property
    @wrap_property(Parameter)
    def capacity(self):
        return self.__capacity

    @capacity.setter
    def capacity(self, v):
        self.__capacity = v
