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
    Water reservoir using the Thornthwaite water balance method
    :cite:p:`1948:thornthwaite_approach` to calculate effective rainfall and
    |AET| from rainfall and |PET| meteorological data.

    Parameters
    ----------
    capacity: dict or `Parameter`, optional
        Soil water holding capacity (mm). 

    h: float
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
            self.capacity = _build_type(capacity, Parameter)
        
        self.h = h
    
    @property
    @wrap_property(Parameter)
    def capacity(self) -> Parameter:
        """
        Soil water holding capacity (mm)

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
        """
        Soil moisture storage (mm)

        Returns
        -------
        `float`
        """
        return self._m.getSoilMoistureStorage()

    @h.setter
    def h(self, v: float) -> None:
        self._m.setSoilMoistureStorage(v)
    
    def production(self, rainfall:float, pet:float) -> dict[str:float]:
        r"""
        Production function.

        Parameters
        ----------
        rainfall: `float`
            Rainfall (mm)
        
        pet: `float`
            |PET| (mm)

        Notes
        -----

        The Thornthwaite water balance model takes as input rainfall :math:`R`
        (mm) and |PET| :math:`E_p` (mm) and calculates effective rainfall
        :math:`R_e` (mm), |AET| :math:`E_a` (mm) and unsatisfied |PET|
        :math:`E_u` (mm) as follows. Let be :math:`S` (mm) 
        (mm) the water level reservoir (soil moisture
        storage). :math:`C` (mm) is the soil water holding capacity
        corresponding to the maximum water level allowed in the reservoir.

        First we consider :math:`R > E_p`. Then

        .. math::

            E_a & = E_p \\
            E_u & = 0 
              S & = S + R - E_p \\

        If :math:`S > C` then

        .. math::

            R_e & = S - C \\
              S & = C

        else :math:`R_e = 0`.

        Conversely, if :math:`E_p > R` then

        .. math::

            E_a & = min(R + S, E_p) \\
              S & = max(0, S - R + E_p) \\
            E_u & = max(0, E_p - E_a) \\
            R_e & = 0

        Returns
        -------
        `dict`
            The output fluxes. Following variables are available as 
            `dict` keys:

            ============ ==============================================
            key          description
            ============ ==============================================
            ``'er'``     Effecive rainfall (mm)

            ``'aet'``    Actual evapotranspiration (mm)

            ``'upet'``   Unsatisfied potential evapotranspiration (mm)
            ============ ==============================================
        """
        return self._m.production(rainfall, pet)
