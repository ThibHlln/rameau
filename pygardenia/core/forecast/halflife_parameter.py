"""This module contains the HalflifeParameter class in Pygardenia.

.. codeauthor:: J.P. Vergnes, BRGM French Geological Survey.
"""

from pygardenia.wrapper import CHalflifeParameter

from pygardenia.core._abstract_wrapper import AbstractWrapper

class HalflifeParameter(CHalflifeParameter, AbstractWrapper):
    """Class that initiates a halflife correction value for forecast.
    
    HalflifeParameters
    ----------
    value: float, optional
        Float corresponding the halflife value.
    """

    _computed_attributes = ('halflife',)

    def __init__(
            self,
            halflife: float = 0.0,
        ) -> None: 
        super().__init__()
        self.halflife = float(halflife)

    
