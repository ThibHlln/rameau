"""
Soil reservoir using the Thornthwaite model :cite:p:`1948:thornthwaite_approach`.
"""

from pygardenia.wrapper import CThornthwaiteReservoir

from pygardenia.core import Parameter
from pygardenia.core._abstract_wrapper import AbstractWrapper

from pygardenia._typing import ParameterType
from pygardenia.core._utils import _build_parameter, wrap_property

class ThornthwaiteReservoir(AbstractWrapper):
    """Soil reservoir using the Thornthwaite model
    :cite:p:`1948:thornthwaite_approach`.

    Parameters
    ----------
    capacity: `dict` or `Parameter`, optional
        Soil water holding capacity (mm). 

    h: `float`
        Soil moisture storage of the reservoir (mm). It is
        the reservoir level. Default to 0 mm.

    Returns
    -------
    `ThornthwaiteReservoir`
    """

    _computed_attributes = "capacity", "h"
    _c_class = CThornthwaiteReservoir

    def __init__(
            self,
            capacity: ParameterType = None,
            h: float = 0.0
        ) -> None: 
        self._init_c()

        if capacity is not None:
            self.capacity = _build_parameter(capacity)
        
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
        the Thornthwaite model :cite:p:`1948:thornthwaite_approach`.

        Parameters
        ----------
        rainfall: `float`
            Rainfall (mm)
        
        pet: `float`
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
