"""
Soil reservoir using the GR3 model :cite:p:`1989:edijatno_model`.
"""

from __future__ import annotations
from pygardenia.wrapper import CProgressiveReservoir

from pygardenia.core import Parameter
from pygardenia.core._abstract_wrapper import AbstractWrapper

from pygardenia._typing import ParameterType
from pygardenia.core._utils import _build_type, wrap_property

class ProgressiveReservoir(AbstractWrapper):
    """Soil reservoir using the GR3 model :cite:p:`1989:edijatno_model`.
    
    Parameters
    ----------
    capacity : `dict` or `Parameter`, optional
        Soil water holding capacity (mm).

    pet_decrease : `bool`, optional
        |PET| decrease when soil water content is lower than 50%.

    h : `float`
        Soil moisture storage of the reservoir (mm). It is
        the reservoir level. Default to 0 mm.

    Returns
    -------
    `ProgressiveReservoir`
    """

    _computed_attributes = "capacity", "pet_decrease", "h"
    _c_class = CProgressiveReservoir

    def __init__(
        self,
        capacity: ParameterType = None,
        pet_decrease: bool = False,
        h: float = 0.0
    ) -> None: 
        self._init_c()

        if capacity is not None:
            self.capacity = _build_type(capacity, Parameter)

        self.pet_decrease = pet_decrease
        self.h = h
    
    @property
    @wrap_property(Parameter)
    def capacity(self) -> Parameter:
        """Soil water holding capacity (mm)

        Returns
        -------
        `Parameter`
        """
        return self._m.getCapacity()

    @capacity.setter
    def capacity(self, v: Parameter) -> None:
        self._m.setCapacity(v._m)

    @property
    def pet_decrease(self) -> bool:
        """ If True, |PET| decrease when soil water content is lower than 50%.

        Returns
        -------
        `bool`
        """
        return self._m.getPetDecrease()

    @pet_decrease.setter
    def pet_decrease(self, v: bool) -> None:
        self._m.setPetDecrease(v)

    @property
    def h(self) -> float:
        """Soil moisture storage (mm)

        Returns
        -------
        `float`
        """
        return self._m.getSoilMoistureStorage()

    @h.setter
    def h(self, v: float) -> None:
        self._m.setSoilMoistureStorage(v)
    
    def production(self, rainfall:float, pet:float) -> dict:
        r"""Production function of the soil reservoir using
        the GR3 model :cite:p:`1989:edijatno_model`.

        Parameters
        ----------
        rainfall : `float`
            Rainfall (mm)
        
        pet : `float`
            |PET| (mm)

        Returns
        -------
        `dict`
            Output fluxes with keys:

            ``'effective_rainfall'``
                Effective rainfall (mm)
            ``'aet'``
                |AET| (mm)
            ``'unsatisfied_pet'``
                |UPET| (mm)

        Notes
        -----
        """
        return self._m.production(rainfall, pet)