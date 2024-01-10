"""This module contains the HalflifeCorrection class in Pygardenia.

.. codeauthor:: J.P. Vergnes, BRGM French Geological Survey.
"""

from typing import Union, Optional

from pygardenia.wrapper import CHalflifeCorrection

from pygardenia.core.forecast import HalflifeParameter
from pygardenia.core._abstract_wrapper import AbstractWrapper
from pygardenia.core._utils import _build_type, wrap_property

class HalflifeCorrection(AbstractWrapper):
    """Class that initiates halflife corrections for forecast.
    
    Parameters
    ----------
    river: dict or :py:class:`pygardenia.core.forecast.HalflifeParameter`, optional
    groundwater: dict or :py:class:`pygardenia.core.forecast.HalflifeParameter`, optional
    """

    _computed_attributes = 'river', 'groundwater'
    _c_class = CHalflifeCorrection

    def __init__(
            self,
            river: Optional[Union[dict, HalflifeParameter]] = None,
            groundwater: Optional[Union[dict, HalflifeParameter]] = None,
        ) -> None: 
        self._init_c()

        if river is not None:
            self.river = _build_type(river, HalflifeParameter)
        if groundwater is not None:
            self.groundwater = _build_type(groundwater, HalflifeParameter)
        
    @property
    @wrap_property(HalflifeParameter)
    def river(self) -> HalflifeParameter:
        return self._m.getRiver()

    @river.setter
    def river(self, v: HalflifeParameter) -> None:
        self._m.setRiver(v._m)
    
    @property
    @wrap_property(HalflifeParameter)
    def groundwater(self) -> HalflifeParameter:
        return self._m.getGroundwater()

    @groundwater.setter
    def groundwater(self, v: HalflifeParameter) -> None:
        self._m.setGroundwater(v._m)



    
