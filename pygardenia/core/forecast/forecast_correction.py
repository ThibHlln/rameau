"""
Halflife correction.
"""

from typing import Union, Optional

from pygardenia.wrapper import CForecastCorrection

from pygardenia.core.forecast import ForecastParameter
from pygardenia.core._abstract_wrapper import AbstractWrapper
from pygardenia.core._utils import _build_type, wrap_property

class ForecastCorrection(AbstractWrapper):
    """
    Halflife correction.
    
    Parameters
    ----------
    river: dict or :py:class:`pygardenia.core.forecast.ForecastParameter`, optional
    groundwater: dict or :py:class:`pygardenia.core.forecast.ForecastParameter`, optional
    """

    _computed_attributes = 'river', 'groundwater'
    _c_class = CForecastCorrection

    def __init__(
            self,
            river: Optional[Union[dict, ForecastParameter]] = None,
            groundwater: Optional[Union[dict, ForecastParameter]] = None,
        ) -> None: 
        self._init_c()

        if river is not None:
            self.river = _build_type(river, ForecastParameter)
        else:
            self.river = ForecastParameter()
        if groundwater is not None:
            self.groundwater = _build_type(groundwater, ForecastParameter)
        else:
            self.groundwater = ForecastParameter()
        
    @property
    @wrap_property(ForecastParameter)
    def river(self) -> ForecastParameter:
        return self._m.getRiver()

    @river.setter
    def river(self, v: ForecastParameter) -> None:
        self._m.setRiver(v._m)
    
    @property
    @wrap_property(ForecastParameter)
    def groundwater(self) -> ForecastParameter:
        return self._m.getGroundwater()

    @groundwater.setter
    def groundwater(self, v: ForecastParameter) -> None:
        self._m.setGroundwater(v._m)



    
