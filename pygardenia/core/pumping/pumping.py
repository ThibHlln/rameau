"""This module contains the Pumping class in Pygardenia.

.. codeauthor:: J.P. Vergnes, BRGM French Geological Survey.
"""

from typing import Union, Optional

from pygardenia.wrapper import CPumping

from pygardenia.core.pumping import PumpingReservoir
from pygardenia.core._abstract_wrapper import AbstractWrapper

from pygardenia._utils import _build_type, wrap_property

class Pumping(CPumping, AbstractWrapper):
    """Class that initiates a set of pumping reservoirs in pygardenia.
    
    Parameters
    ----------
    river: dict or :py:class:`pygardenia.core.pumping.PumpingReservoir`, optional
    groundwater: dict or :py:class:`pygardenia.core.pumping.PumpingReservoir`, optional
    """

    _computed_attributes = ("river", "groundwater")

    def __init__(
            self,
            river: Optional[Union[dict, PumpingReservoir]] = None,
            groundwater: Optional[Union[dict, PumpingReservoir]] = None,
        ) -> None: 
        super().__init__()

        self.river: PumpingReservoir
        self.groundwater: PumpingReservoir

        if river is not None:
            self.river = _build_type(river, PumpingReservoir)
        if groundwater is not None:
            self.groundwater = _build_type(groundwater, PumpingReservoir)
    
    @property
    @wrap_property(PumpingReservoir)
    def river(self):
        return self.__river

    @river.setter
    def river(self, v):
        self.__river = v

    @property
    @wrap_property(PumpingReservoir)
    def groundwater(self):
        return self.__groundwater

    @groundwater.setter
    def groundwater(self, v):
        self.__groundwater = v