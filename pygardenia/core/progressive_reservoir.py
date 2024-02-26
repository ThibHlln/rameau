"""
Progressive reservoir.
"""

from pygardenia.wrapper import CProgressiveReservoir

from pygardenia.core import Parameter
from pygardenia.core._abstract_wrapper import AbstractWrapper

from pygardenia._typing import ParameterType
from pygardenia.core._utils import _build_type, wrap_property

class ProgressiveReservoir(AbstractWrapper):
    """
    Progressive reservoir.
    
    Parameters
    ----------
    capacity: dict or :py:class:`pygardenia.core.Parameter`, optional
        Soil water holding capacity (mm).
    pet_decrease: bool, optional
        |PET| decrease when soil water content is lower than 50%.

    Notes
    -----


    Returns
    -------
    :class:`pygardenia.core.ProgressiveReservoir`
    """

    _computed_attributes = "capacity", "pet_decrease"
    _c_class = CProgressiveReservoir

    def __init__(
        self,
        capacity: ParameterType = None,
        pet_decrease: bool = False
    ) -> None: 
        self._init_c()

        if capacity is not None:
            self.capacity = _build_type(capacity, Parameter)

        self.pet_decrease = pet_decrease
    
    @property
    @wrap_property(Parameter)
    def capacity(self) -> Parameter:
        return self._m.getCapacity()

    @capacity.setter
    def capacity(self, v: Parameter) -> None:
        self._m.setCapacity(v._m)

    @property
    def pet_decrease(self) -> bool:
        return self._m.getPetDecrease()

    @pet_decrease.setter
    def pet_decrease(self, v: bool) -> None:
        self._m.setPetDecrease(v)