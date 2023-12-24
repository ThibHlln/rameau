"""This module contains the Pumping class in Pygardenia.

.. codeauthor:: J.P. Vergnes, BRGM French Geological Survey.
"""

from typing import Union, Optional

from pygardenia.wrapper import CPumping

from pygardenia.core.pumping import PumpingReservoir
from pygardenia.core._abstract_wrapper import AbstractWrapper

from pygardenia.core._utils import _build_type, wrap_property

class Pumping(AbstractWrapper):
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
        self._m = CPumping()

        self.river: PumpingReservoir
        self.groundwater: PumpingReservoir

        if river is not None:
            self.river = _build_type(river, PumpingReservoir)
        if groundwater is not None:
            self.groundwater = _build_type(groundwater, PumpingReservoir)
    
    @property
    @wrap_property(PumpingReservoir)
    def river(self):
        return self._m.river

    @river.setter
    def river(self, v: PumpingReservoir):
        self._m.river = v._m

    @property
    @wrap_property(PumpingReservoir)
    def groundwater(self):
        return self._m.groundwater

    @groundwater.setter
    def groundwater(self, v: PumpingReservoir):
        self._m.groundwater = v._m