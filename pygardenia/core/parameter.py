"""This module contains the Parameter class in Pygardenia.

.. codeauthor:: J.P. Vergnes, BRGM French Geological Survey.
"""

from pygardenia.wrapper import CParameter

from pygardenia.core._abstract_wrapper import AbstractWrapper

class Parameter(CParameter, AbstractWrapper):
    """Class that initiates a Pygardenia parameter.
    
    Parameters
    ----------
    value: float, optional
        Float corresponding the parameter value.
    opti: bool, optional
        Defines whether the parameter is to be optimized or not 
        (Default=True).
    lower: float, optional
        Float corresponding to the lower bound of the parameter value for the 
        Rosenbrock method.
    upper: float, optional
        Float corresponding to the upper bound of the parameter value for the 
        Rosenbrock method.
    sameas: int, optional
        Integer specifying the watershed identifier to which this parameter
        must be equal if opti=True. A value of 0 indicates that this parameter 
        will be optimized independently of the other watersheds.
    
    Examples
    --------
    A minimal working example of the Parameter class is shown below:

    >>> p = Parameter(value=2, opti=True, lower=-0.2, upper=0.2)
    """

    _computed_attributes = ('value', 'opti', 'lower', 'upper', 'sameas')

    def __init__(
            self,
            value: float = 0.0,
            opti: bool = False,
            lower: float = 0.0,
            upper: float = 0.0,
            sameas: int = 0
        ) -> None: 
        super().__init__()
        self.value = float(value)
        self.opti = opti
        self.lower = float(lower)
        self.upper = float(upper)
        self.sameas = int(sameas)

    
