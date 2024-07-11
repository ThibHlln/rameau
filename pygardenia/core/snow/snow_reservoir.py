"""
Snow reservoir.
"""

from typing import Union, Optional

from pygardenia.wrapper import CSnowReservoir

from pygardenia.core.parameter import Parameter
from pygardenia.core.snow import DegreeDayParameters, SnowCorrectionParameters
from pygardenia.core._abstract_wrapper import AbstractWrapper

from pygardenia._typing import ParameterType
from pygardenia.core._utils import _build_type, wrap_property

class SnowReservoir(AbstractWrapper):
    """Snow reservoir.
    
    Parameters
    ----------
    melting : `dict` or `Parameter`, optional
        |SWE| likely to melt daily from caloris of the soil (:math:1/10
        \mathrm{mm.day^{-1}}).

    retention : `dict` or `Parameter`, optional
        Maximum water retention of the snowpack (%).

    degree_day : `dict` or `DegreeDayParameters`, optional
        Degree day model parameters.

    snow_correction : `dict` or `SnowCorrectionParameters`, optional
        Correction terms of meteorological inputs applied during the snow
        melting physical processes.

    swe : `float`
        Snow water equivalent (mm).

    r : `float`
        Water retention (%).

    Returns
    -------
    `SnowReservoir`
    """

    _computed_attributes = (
        "melting", "retention", "degree_day", "snow_correction", "swe", "r"
    )
    _c_class = CSnowReservoir

    def __init__(
            self,
            melting: ParameterType = None,
            retention: ParameterType = None,
            degree_day: Optional[Union[dict, DegreeDayParameters]] = None,
            snow_correction: Optional[Union[dict, SnowCorrectionParameters]] = None,
            swe: float = 0,
            r: float = 0
        ) -> None: 
        self._init_c()

        if melting is not None:
            self.melting = _build_type(melting, Parameter)
        if retention is not None:
            self.retention = _build_type(retention, Parameter)
        if degree_day is not None:
            self.degree_day = _build_type(degree_day, DegreeDayParameters)
        if snow_correction is not None:
            self.snow_correction = _build_type(
                snow_correction, SnowCorrectionParameters
            )
        
        self.swe = swe
        self.r = r
    
    @property
    @wrap_property(Parameter)
    def melting(self) -> Parameter:
        """|SWE| likely to melt daily from caloris of the soil (:math:1/10
        \mathrm{mm.day^{-1}}).

        Returns
        -------
        `Parameter`
        """
        return self._m.getMelting()

    @melting.setter
    def melting(self, v: Parameter) -> None:
        self._m.setMelting(v._m)

    @property
    @wrap_property(Parameter)
    def retention(self) -> Parameter:
        """Maximum water retention of the snowpack (%).

        Returns
        -------
        `Parameter`
        """
        return self._m.getRetention()

    @retention.setter
    def retention(self, v: Parameter) -> None:
        self._m.setRetention(v._m)

    @property
    @wrap_property(DegreeDayParameters)
    def degree_day(self) -> DegreeDayParameters:
        """Degree day model parameters.

        Returns
        -------
        `DegreeDayParameters`
        """
        return self._m.getDegreeDay()

    @degree_day.setter
    def degree_day(self, v: DegreeDayParameters) -> None:
        self._m.setDegreeDay(v._m)

    @property
    @wrap_property(SnowCorrectionParameters)
    def snow_correction(self) -> SnowCorrectionParameters:
        """Correction terms of meteorological inputs applied during the snow
        melting physical processes.

        Returns
        -------
        `SnowCorrectionParameters`
        """
        return self._m.getSnowCorrection()

    @snow_correction.setter
    def snow_correction(self, v: SnowCorrectionParameters) -> None:
        self._m.setSnowCorrection(v._m)

    @property
    def swe(self) -> float:
        """Snow water equivalent (mm).

        Returns
        -------
        `float`
        """
        return self._m.getSnowDepth()

    @swe.setter
    def swe(self, v: float) -> None:
        self._m.setSnowDepth(v)

    @property
    def r(self) -> float:
        """Water retention (%).

        Returns
        -------
        `float`
        """
        return self._m.getWaterRetention()

    @r.setter
    def r(self, v: float) -> None:
        self._m.setWaterRetention(v)

    def production(
            self,
            rainfall:float,
            pet:float,
            temperature:float,
            snow:Optional[float] = None,
            deltat:float = 86400,
        ) -> dict[str:float]:
        r"""Production function of the snow reservoir.

        Parameters
        ----------
        rainfall : `float`
            Rainfall data (mm).

        pet : `float`
            |PET| data (mm).

        temperature : `float`
            Temperature data (mm).

        snow : `float`, optional
            Snow data (mm).

        deltat : `float`, optional
            Time step length (s)
        
        Returns
        -------
        `dict`
            Output fluxes with keys:

            ``'snow_melt_to_soil'``
                Snow melting toward the soil (mm)
            ``'snow_melt'``
                Snow melting contributing to effective rainfall (mm)
            ``'runoff'``
                Snow runoff contributing to effective rainfall (mm)
            ``'aet'``
                |AET| (mm)
            ``'upet'``
                |UPET| (mm)

        Notes
        -----
        In |pygardenia|, the snow reservoir produces snow melting :math:`M_s`
        (mm) and snow runoff :math:`R_r` (mm) according to the values of rainfall
        :math:`R` (mm), |PET| :math:`E_p` (mm), temperature :math:`T` (°C) and,
        if available, snow :math:`R_s` (mm). :math:`M_s` and :math:`R_r` are
        added then to the effective rainfall produced by the soil reservoir.

        The |SWE| :math:`S` (mm) determines how much water the snowpack of the
        reservoir contains. The liquid water retention :math:`r` (-) corresponds
        to the fraction of :math:`S` bounded by capillarity to the snowpack.

        During a time step, snow melting occurs according to a succession of
        physical processes:

        #. Snow melting by soil calories :math:`M_{soil}` (mm),
        #. Snow melting using a degree day model :math:`M_{dd}` (mm),
        #. Snow melting by rainfall calories :math:`M_{rain}` (mm) if :math:`R >
           E_p`. If :math:`R < E_p`, |PET| may not be fully satisfied
           by rainfall and the rest may be taken from the snow by sublimation,
           leading to the calculation of an |AET| from the snow :math:`E_a`
           (mm) and an |UPET| :math:`E_u`.

        :math:`M_{soil}` participates in feeding the soil reservoir while 
        :math:`M_{dd} + M_{rain}` are partitioned between storage in the snow pack,
        :math:`M_s` and :math:`R_r`.

        In the following section, :math:`S_{0}` designates the initial |SWE| at
        the begining of the time step of duration :math:`\Delta t` (s), and
        :math:`S` and :math:`S'` the evolving |SWE| during all the snow
        melting processes.

        **Correction of meteorological inputs**

        Before proceeding snow melting processes, :math:`T` is eventually
        corrected by a temperature correction term :math:`T_c` (°C) in order to
        correct the possible discrepancies affecting the model input temperature:

        .. math::

            T = T + T_c.

        **Snow melting by soil calories**

        If :math:`S > 0`, snow can melt daily under the action of the calories
        released by the soil. The |SWE| likely to melt in this way is noted as
        :math:`S_{soil}` (1/10 :math:`\mathrm{mm.day^{-1}}`):

        .. math::

            S & = max \left (S_0 - \frac{\Delta t}{86400}S_{soil}, 0 \right ) \\
            M_{soil} & = S_0 - S.

        **Degree day model**

        A degree day model assumes that, for each 1°C over 0°C, a certain depth
        of snow will be melted. The degree day parameters are the degree day
        factor :math:`C_{dd}` (:math:`\mathrm{mm.°C^{-1}.day^{-1}}`) and the 
        temperature threshold :math:`T_{dd}` (°C) above which melting occurs. If 
        :math:`T > 0`:

        .. math::

            S' &= max \left (S - \frac{\Delta t}{86400}C_{dd}(T - T_{dd}), 0 \right ) \\
            M_{dd} &= S' - S \\
            S & = S'.

        Snow melting by rainfall calories:

        If :math:`R > E_p` and :math:`T > 0`, snow can melt under the action of
        the rainfall calories:

        .. math::

            S' &= max \left (S - (1 + 0.01C_{rain})\frac{(R - E_p)T}{79.7}, 0 \right ) \\
            M_{rain} &= S'- S \\
            S &= S'.

        The latent heat of fusion of water is 79.7 calories per gram.
        :math:`C_{rain}` (%) is a correction factor that can be eventually
        applied.

        **Sublimation of snow**
        
        If :math:`R < E_p`, :math:`E_a` and :math:`E_u` (mm) are
        calculated as follows:

        .. math::

            S' &= max(S - ((1 +0.01C_{p})E_p - R), 0) \\
            E_a &= S - S' \\
            E_u &= max(E_p - E_a, 0) \\
            S & = S'.
        
        The correction term :math:`C_{p}` (%) corrects :math:`E_p` since the
        evaporation rate is not necessarily the same between the soil reservoir
        and the snowpack.
        
        **Snow melting and runoff calculation**

        Assuming that :math:`M_{soil}` feeds directly the soil reservoir, the
        free liquid water in the snowpack :math:`W_a` (mm) is:
    
        .. math::

            W_a = M_{dd} + M_{rain} + max(R - E_p, 0)

        The total available liquid water in the snowpack is equal to the
        addition of the bounded water :math:`r_{0}S_0` and the free water
        :math:`W_a`. If :math:`r_0 < r_{max}`.
        
        A part of this total available liquid water, denoted :math:`W_d`, will
        resplenish the snowpack in order to :math:`r` to reach the maximum snow
        retention :math:`r_{max}` (%):

        .. math::

            r & = min \left (\frac{r_{0}S_0 + W_a}{S}, 0.01r_{max} \right ) \\
            W_d & = min((r_{max} - r)S, W_a) \\
            S & = S + W_d.

        :math:`1 - \frac{W_d}{W_a}` is the fraction of the total liquid
        available water available that contribute either to :math:`M_s` or to
        :math:`R_r`:

        .. math::

            M_s & = M_s  \left (1 - \frac{W_d}{W_a} \right) \\
            R_r & = max \left( \left( R - E_p \right) \left( 1 - \frac{W_d}{W_a} \right), 0 \right) 
        """
        deltat = int(deltat)
        if snow is None:
            snow = 1e+20
        return self._m.production(rainfall, pet, snow, temperature, deltat)