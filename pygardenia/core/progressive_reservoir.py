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
        The GR3 model takes as input rainfall :math:`R` (mm) and |PET|
        :math:`E_p` (mm). The soil water holding capacity :math:`A` (mm)
        is the maximum water level allowed in the reservoir and
        :math:`S` (mm) is the water level of the reservoir.

        If :math:`R \gt E_p`, the amount of water that effectively feeds the
        soil reservoir over a time step is equal to :math:`R'=R - E_p`. Then,
        the effective rainfall :math:`R_e` (mm) is computed as follows:

        .. math::

            R_e = \left ( \frac{S}{A} \right )^2 R'
        
        and the complement to 1 of this fraction :math:`(1 - \left (
        \frac{S}{A})^2 \right )R'` will contribute to varying :math:`S`. For an
        elementary amount of rainfall :math:`dR'`
        :cite:p:`1995:makhlouf_relation`:

        .. math::

            dS = \left ( 1 - \left ( \frac{S}{A} \right )^2 \right )dR'.
        
        By integrating this equation over the time step:

        .. math::

            S_2 = \frac{
                    S_1 + A\tanh \left ( \frac{R'}{A} \right )
                }{
                    1 + \frac{S_1}{A}\tanh \left (\frac{R'}{A} \right )
                }.

        with :math:`S_1` and :math:`S_2` the water level before and after the
        time step respectively. |AET| :math:`E_a` (mm) and |UPET| :math:`E_u`
        (mm) are calculated as follows:

        .. math::

            E_a & = E_p \\
            E_u & = 0.
            
        Conversely, if :math:`R < E_p`, the soil reservoir is subject to the
        |PET| :math:`E'=R-E_p` and 

        .. math::

            E_a = \frac{S}{A} \left (2 - \frac{S}{A} \right )E'.
    
        For an elementary change of |PET| :math:`dE'` the reduction of :math:`S`
        is expressed as follows :cite:p:`1995:makhlouf_relation`:

        .. math::

            dS = -\frac{S}{A} \left (2 - \frac{S}{A} \right )dE.
        
        By integrating this equation over the time step:

        .. math::

            S_2 = S_1\frac{
                1 - \tanh \left ( \frac{E'}{A} \right )
                } {
                    1 + \left (1 - \frac{S}{A} \right )
                        \tanh \left (\frac{E'}{A} \right )
                }
        
        and then

        .. math::

            E_u = E_p - E_a.
        """
        return self._m.production(rainfall, pet)