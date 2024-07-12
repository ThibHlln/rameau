"""
Transfer reservoir.
"""

from typing import Union, Optional

from pygardenia.wrapper import CTransferReservoir

from pygardenia.core.parameter import Parameter
from pygardenia.core import OverflowParameters
from pygardenia.core._abstract_wrapper import AbstractWrapper

from pygardenia._typing import ParameterType
from pygardenia.core._utils import _build_type, wrap_property

class TransferReservoir(AbstractWrapper):
    """Transfer reservoir.
    
    Parameters
    ----------
    halflife : `dict` or `Parameter`, optional
        Half-life characterizing the exponential decay of the transfer reservoir
        water level (month)

    runsee : `dict` or `Parameter`, optional
        Water level value defining the partition between surface
        runoff and seepage (mm)

    overflow : `dict` or `OverflowParameters`, optional
        Overflow parameters.

    h : float
        Transfer reservoir water level (mm).

    Returns
    -------
    `TransferReservoir`
    """

    _computed_attributes = "halflife", "runsee", "overflow", "h"
    _c_class = CTransferReservoir

    def __init__(
        self,
        halflife: ParameterType = None,
        runsee: ParameterType = None,
        overflow: Optional[Union[dict, OverflowParameters]] = None,
        h: float = 0
    ) -> None: 
        self._init_c()

        if halflife is not None:
            self.halflife = _build_type(halflife, Parameter)
        if runsee is not None:
            self.runsee = _build_type(runsee, Parameter)
        if overflow is not None:
            self.overflow = _build_type(overflow, OverflowParameters)
        
        self.h = h
    
    @property
    @wrap_property(Parameter)
    def halflife(self) -> Parameter:
        """Half-life characterizing the exponential decay of the transfer
        reservoir water level (month)

        Returns
        -------
        `Parameter`
        """
        return self._m.getHalflife()

    @halflife.setter
    def halflife(self, v: Parameter) -> None:
        self._m.setHalflife(v._m)

    @property
    @wrap_property(Parameter)
    def runsee(self) -> Parameter:
        """Water level value defining the partition between surface
        runoff and seepage (mm).

        Returns
        -------
        `Parameter`
        """
        return self._m.getRunsee()

    @runsee.setter
    def runsee(self, v: Parameter) -> None:
        self._m.setRunsee(v._m)

    @property
    @wrap_property(OverflowParameters)
    def overflow(self) -> OverflowParameters:
        """Overflow parameters.
        
        Returns
        -------
        `OverflowParameters`
        """
        return self._m.getOverflow()

    @overflow.setter
    def overflow(self, v) -> None:
        self._m.setOverflow(v._m)

    @property
    def h(self) -> float:
        """Transfer reservoir water level (mm).

        Returns
        -------
        `float`
        """
        return self._m.getH()

    @h.setter
    def h(self, v: float) -> None:
        self._m.setH(v)

    def transfer(
            self,
            effective_rainfall: float,
            deltat: float = 86400
        ) -> dict[str:float]:
        r"""Transfer function.

        Parameters
        ----------
        effective_rainfall : `float`
            Effective rainfall (mm).
        
        deltat : `float`, optional
            Time step duration (s).

        Returns
        -------
        `dict`
            Output fluxes with keys:

            ``'runoff'``
                Runoff (mm)
            ``'seepage'``
                Seepage to groundwater (mm)
            ``'overflow'``
                Overflow (mm)
        
        Notes
        -----
        These notes take up and complete the elements already described in the previous user guide of
        the :program:`gardenia` software :cite:p:`1984:roche_simulation, 2014:thiery_gardenia`.

        Instanteneous runoff :math:`q_r` (:math:`\mathrm{mm.s^{-1}}`) and seepage
        :math:`q_s` (:math:`\mathrm{mm.s^{-1}}`) take place simultaneously according to
        two types of reservoir draining:

        .. math::

            q_r &= \frac{H^2}{\tau H_{rs}} \\
            q_s &= \frac{H}{\tau}.
        
        :math:`\tau` (s) is a time constante defining the exponential decay of 
        the water level in the reservoir :math:`H` (mm). :math:`\tau` is related
        to the half-life parameter :math:`t_{1/2}` (month) through the relation:

        .. math::

            \tau = (30.41 \cdot 86400)\frac{t_{1/2}}{\ln(2)}.
        
        :math:`H_{rs}` (-) is the water level leading to an equal distribution
        between :math:`q_r` and :math:`q_s`. If :math:`H > H_{rs}`, the rapid
        flow :math:`q_r` is preponderant. If :math:`H < H_{rs}`, the slow flow
        :math:`q_s` is preponderant.

        :math:`H` decreases during a time step according to the following equation:

        .. math::
            :label: eq:H

            \frac{dH}{dt} = -q_r -q_s.

        In |pygardenia|, the transfer reservoir is fed at the beginning of each
        time step of duration :math:`\Delta t` by a sudden inflow of effective
        rainfall :math:`R_e` coming from the soil reservoir in the form of a
        Dirac. At the beginning of each time step (:math:`t = 0`), :math:`H(t=0)
        = H_0 = H_p + R_e`, with :math:`H_p` the value of :math:`H` at the end
        of the previous time step.

        Eventually overflow may occur if the overflow threshold parameter
        :math:`H_o` is strictly greater than 0. In this case, if :math:`H_0 >
        H_o`, the overflow :math:`Q_o` is produced according to a linear
        exponential draining of half-life :math:`t_{1/2}^o` (unit in number of
        time step) and :math:`H_0` is updated in consequence:

        .. math::

            Q_o &= \frac{H_0 - H_{o}}{T_o} \\
            H_1 &= max(H_0 - Q_o, 0.) \\
            Q_o &= H_1 - H_0
        
        with 

        .. math::

            T_{o} = \frac{1}{1 - \exp \left(-\frac{\ln2}{t_{1/2}^{o}} \right)}.

        The analytical solution of the equation :eq:`eq:H` is:

        .. math::

            H(t) &= \frac{AH_{rs}\exp \left (\frac{-t}{\tau} \right )}{1 - A\exp \left (\frac{-t}{\tau} \right )} \\
               A &= \frac{1}{1 + \frac{H_{rs}}{H_0}}.
        
        Integrating :math:`q_s` between 0 and :math:`\Delta t` gives the volume
        of water flowing during the time step :math:`Q_s`:

        .. math::

            Q_s & = H_{rs}\ln \left ( \frac{1 - A \exp \left (-\frac{\Delta t}{\tau} \right )}{1 - A} \right ) \\
                & = H_{rs}\ln \left ( 1 + \frac{H_0}{H_{rs}} \left (1 - A\exp \left(-\frac{\Delta t}{\tau} \right ) \right ) \right ) \\
                & = H_{rs}\ln \left ( 1 + \frac{H_0}{T_{h}H_{rs}} \right )
        
        with:
        
        .. math::

            T_{h} = \frac{1}{1 - \exp \left(-\frac{\Delta t}{\tau} \right)}.
        
        Conservation of mass gives :

        .. math::

            Q_{r} & = (H_0 - H(\Delta t)) - Q_s \\
                  & = H_0 - H_0\frac{T_h - 1}{T_h + \frac{H_0}{H_{rs}}} - H_{rs}\ln \left (1 + \frac{H_0}{H_{rs}T_h} \right ).
        """
        return self._m.transfer(effective_rainfall, int(deltat))