"""This module contains the ProgressiveReservoir class in Pygardenia.

.. codeauthor:: J.P. Vergnes, BRGM French Geological Survey.
"""

from pygardenia.wrapper import CProgressiveReservoir

from pygardenia.core import Parameter
from pygardenia.core._abstract_wrapper import AbstractWrapper

from pygardenia._typing import ParameterType
from pygardenia.core._utils import _build_type, wrap_property, _check_bool

class ProgressiveReservoir(AbstractWrapper):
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
        self._m = CProgressiveReservoir()

        self.capacity: Parameter

        if capacity is not None:
            self.capacity = _build_type(capacity, Parameter)

        _check_bool(pet_decrease)
        self.pet_decrease = pet_decrease
    
    @property
    @wrap_property(Parameter)
    def capacity(self):
        return self._m.capacity

    @capacity.setter
    def capacity(self, v: Parameter):
        self._m.capacity = v._m
