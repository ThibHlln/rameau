"""
Correction parameters.
"""

from rameau.wrapper import CCorrection

from rameau.core import Parameter
from rameau.core._abstract_wrapper import AbstractWrapper

from rameau._typing import ParameterType
from rameau.core._utils import _build_parameter, wrap_property

class CorrectionParameters(AbstractWrapper):
    """Correction parameters used when runing a simulation.
    
    Parameters
    ----------
    area : `dict` or `Parameter`, optional
        Factor correcting the drainage area of the watershed (-). Should be
        optimized only when drainage area is poorly known (e.g. loss in karstic
        watershed, multiple watershed outlets, water source supply).

    pet : `dict` or :class:`rameau.core.Parameter`, optional
        |PET| correction factor (%) designed to compensate for any poor
        representativeness of observed |PET| data obtained from scattered
        meteorological stations. This correction is applied to all time steps.

    rainfall : dict or :class:`rameau.core.Parameter`, optional
        Rainfall correction factor (%) designed to compensate for any poor
        representativeness of observed rainfall data obtained from scattered
        meteorological stations. This correction is applied both to liquid and
        snow rainfall at all time steps. Should be optimized only when rainfall
        is poorly known (e.g. mountainous areas).
    
    Returns
    -------
    `CorrectionParameters`
    
    Notes
    -----
    The |PET| correction coefficient also takes into account cultural factors
    defining maximum evaporation at a given vegetative stage.
    
    Examples
    --------

    To multiply the drainage area by 1.2 and to increase |PET| by 5% at all time
    steps:

    >>> area = rm.Parameter(value=0.2)
    >>> pet = dict(value=5)
    >>> corrections = rm.CorrectionParameters(area=area, pet=pet)
    >>> round(corrections.area.value, 6)
    0.2
    >>> corrections.pet.value
    5.0

    To optimize the correction coefficient of drainage area between 0.3 and 3:

    >>> area = rm.Parameter(lower=0.3, upper=3, opti=True)
    >>> corrections = rm.CorrectionParameters(area=area)
    >>> corrections.area.opti
    True
    """

    _computed_attributes = "area", "pet", "rainfall"
    _c_class = CCorrection

    def __init__(
            self,
            area: ParameterType = None,
            pet: ParameterType = None,
            rainfall: ParameterType = None,
        ) -> None: 
        self._init_c()

        if area is not None:
            self.area = _build_parameter(area)
        if pet is not None:
            self.pet = _build_parameter(pet)
        if rainfall is not None:
            self.rainfall = _build_parameter(rainfall)
    
    @property
    @wrap_property(Parameter)
    def area(self) -> Parameter:
        """Factor correcting the drainage area of the watershed (-).

        Returns
        -------
        `Parameter`
        """
        return self._m.getArea()

    @area.setter
    def area(self, v: Parameter) -> None:
        self._m.setArea(v._m)

    @property
    @wrap_property(Parameter)
    def pet(self):
        """|PET| correction factor (%).

        Returns
        -------
        `Parameter`
        """
        return self._m.getPet()

    @pet.setter
    def pet(self, v: Parameter) -> None:
        self._m.setPet(v._m)

    @property
    @wrap_property(Parameter)
    def rainfall(self):
        """Rainfall correction factor (%).

        Returns
        -------
        `Parameter`
        """
        return self._m.getRainfall()

    @rainfall.setter
    def rainfall(self, v: Parameter) -> None:
        self._m.setRainfall(v._m)