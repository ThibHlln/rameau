"""
Parameter.
"""

from pygardenia.wrapper import CParameter

from pygardenia.core._abstract_wrapper import AbstractWrapper


class Parameter(AbstractWrapper):
    """
    Parameter.
    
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

    _computed_attributes = 'value', 'opti', 'lower', 'upper', 'sameas'
    _c_class = CParameter

    def __init__(
        self,
        value: float = 0.0,
        opti: bool = False,
        lower: float = 0.0,
        upper: float = 0.0,
        sameas: int = 0
    ) -> None: 
        self._init_c()
        self.value = value
        self.opti = opti
        self.lower = lower
        self.upper = upper
        self.sameas = sameas
    
    @property
    def value(self) -> float:
        return self._m.value
    
    @value.setter
    def value(self, v: float):
        self._m.value = float(v)

    @property
    def lower(self) -> float:
        return self._m.lower
    
    @lower.setter
    def lower(self, v) -> None:
        self._m.lower = float(v)

    @property
    def upper(self) -> float:
        return self._m.upper
    
    @upper.setter
    def upper(self, v) -> None:
        self._m.upper = float(v)

    @property
    def opti(self) -> bool:
        return self._m.opti
    
    @opti.setter
    def opti(self, v) -> None:
        self._m.opti = v

    @property
    def sameas(self) -> int:
        return self._m.sameas
    
    @sameas.setter
    def sameas(self, v) -> None:
        self._m.sameas = int(v)