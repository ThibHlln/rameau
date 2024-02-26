"""
Thornthwaite reservoir.
"""

from pygardenia.wrapper import CThornthwaiteReservoir

from pygardenia.core import Parameter
from pygardenia.core._abstract_wrapper import AbstractWrapper

from pygardenia._typing import ParameterType
from pygardenia.core._utils import _build_type, wrap_property

class ThornthwaiteReservoir(AbstractWrapper):
    """
    Thornthwaite reservoir.

    Parameters
    ----------
    capacity: dict or :class:`pygardenia.core.Parameter`, optional
        Soil water holding capacity (mm).
    
    Notes
    -----
    :cite:p:`1948:thornthwaite_approach`
    
    Returns
    -------
    :class:`pygardenia.core.ThornthwaiteReservoir`
    """

    _computed_attributes = "capacity",
    _c_class = CThornthwaiteReservoir

    def __init__(self, capacity: ParameterType = None) -> None: 
        self._init_c()

        if capacity is not None:
            self.capacity = _build_type(capacity, Parameter)
    
    @property
    @wrap_property(Parameter)
    def capacity(self) -> Parameter:
        return self._m.getCapacity()

    @capacity.setter
    def capacity(self, v: Parameter) -> None:
        self._m.setCapacity(v._m)
