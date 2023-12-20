"""This module contains the ProgressiveReservoir class in Pygardenia.

.. codeauthor:: J.P. Vergnes, BRGM French Geological Survey.
"""

from pygardenia.wrapper import CProgressiveReservoir

from pygardenia.core import Parameter
from pygardenia.core._abstract_wrapper import AbstractWrapper

from pygardenia._typing import ParameterType
from pygardenia._utils import _build_type, wrap_property

class ProgressiveReservoir(CProgressiveReservoir, AbstractWrapper):
    """Class that initiates a progressive reservoir in pygardenia.
    
    Parameters
    ----------
    capacity: dict or :py:class:`pygardenia.core.Parameter`, optional
    pet_decrease: bool, optional
    """

    _computed_attributes = ("capacity", "pet_decrease")

    def __init__(
            self,
            capacity: ParameterType = None,
            pet_decrease: bool = False
        ) -> None: 
        super().__init__()

        self.capacity: Parameter

        if capacity is not None:
            self.capacity = _build_type(capacity, Parameter)

        self.pet_decrease = pet_decrease
    
    @property
    @wrap_property(Parameter)
    def capacity(self):
        return self.__capacity

    @capacity.setter
    def capacity(self, v):
        self.__capacity = v
