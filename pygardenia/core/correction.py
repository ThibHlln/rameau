"""
Correction parameters.
"""

from pygardenia.wrapper import CCorrection

from pygardenia.core import Parameter
from pygardenia.core._abstract_wrapper import AbstractWrapper

from pygardenia._typing import ParameterType
from pygardenia.core._utils import _build_type, wrap_property

class CorrectionParameters(AbstractWrapper):
    """Correction parameters used when runing a simulation.
    
    Parameters
    ----------
    area : `dict` or `Parameter`, optional
        Multiplicative coefficient (-) correcting the drainage area of the
        watershed. Should be optimized only when drainage area is poorly known
        (e.g. loss in karstic watershed, multiple watershed outlets, water
        source supply). Recommended initial value: 0.

    pet : `dict` or :class:`pygardenia.core.Parameter`, optional
        |PET| water level correction coefficient (%) designed to compensate for
        any poor representativeness of observed |PET| data obtained from
        scattered meteorological stations. This correction is applied to all
        time steps.  Recommended inital value: 0%.

    rainfall : dict or :class:`pygardenia.core.Parameter`, optional
        Rainfall water level correction coefficient (%) designed to compensate
        for any poor representativeness of observed rainfall data obtained from
        scattered meteorological stations. This correction is applied both to
        liquid and snow rainfall at all time steps. Should be optimized only
        when rainfall is poorly known (e.g. mountainous areas). Recommended
        inital value: 0%.
    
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

    >>> area = pg.Parameter(value=0.2)
    >>> pet = dict(value=5)
    >>> corrections = pg.CorrectionParameters(area=area, pet=pet)
    >>> round(corrections.area.value, 6)
    0.2
    >>> corrections.pet.value
    5.0

    To optimize the correction coefficient of drainage area between 0.3 and 3:

    >>> area = pg.Parameter(lower=0.3, upper=3, opti=True)
    >>> corrections = pg.CorrectionParameters(area=area)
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
            self.area = _build_type(area, Parameter)
        if pet is not None:
            self.pet = _build_type(pet, Parameter)
        if rainfall is not None:
            self.rainfall = _build_type(rainfall, Parameter)
    
    @property
    @wrap_property(Parameter)
    def area(self) -> Parameter:
        """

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
        """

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
        """

        Returns
        -------
        `Parameter`
        """
        return self._m.getRainfall()

    @rainfall.setter
    def rainfall(self, v: Parameter) -> None:
        self._m.setRainfall(v._m)