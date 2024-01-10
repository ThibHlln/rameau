"""This module contains the HalflifeParameter class in Pygardenia.

.. codeauthor:: J.P. Vergnes, BRGM French Geological Survey.
"""

from pygardenia.wrapper import CHalflifeParameter

from pygardenia.core._abstract_wrapper import AbstractWrapper

class HalflifeParameter(AbstractWrapper):
    """Class that initiates a halflife correction value for forecast.
    
    HalflifeParameters
    ----------
    value: float, optional
        Float corresponding the halflife value.
    """

    _computed_attributes = 'halflife',
    _c_class = CHalflifeParameter

    def __init__(
            self,
            halflife: float = 0.0,
        ) -> None: 
        self._init_c()

        self.halflife = float(halflife)
    
    @property
    def halflife(self) -> float:
        return self._m.getHalflife()
    
    @halflife.setter
    def halflife(self, v: float) -> None:
        self._m.setHalflife(v)

    
