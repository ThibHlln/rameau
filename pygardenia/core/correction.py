"""This module contains the CorrectionParameters class in Pygardenia.

.. codeauthor:: J.P. Vergnes, BRGM French Geological Survey.
"""

from pygardenia.wrapper import CCorrection

from pygardenia.core import Parameter
from pygardenia.core._abstract_wrapper import AbstractWrapper

from pygardenia._typing import ParameterType
from pygardenia._utils import _build_type, wrap_property

class CorrectionParameters(CCorrection, AbstractWrapper):
    """Class that initiates a set of correction parameters.
    
    Parameters
    ----------
    area: dict or :py:class:`pygardenia.core.Parameter`, optional
        Multiplicative coefficient (-) correcting the drainage area used for
        computing discharge at watershed outlet.

        Should be optimized only when drainage area is poorly known (e.g. loss
        in karstic watershed, multiple watershed outlets, water source supply).

        Recommanded initial value: 0
    pet: dict or :py:class:`pygardenia.core.Parameter`, optional
        Potential EvapoTranspiration (PET) water level correction coefficient
        (%) designed to compensate for any poor representativeness of observed
        PET data obtained from scattered meteorological stations. This
        correction is applied to all time steps.

        Recommended inital value: 0%.
    rainfall: dict or :py:class:`pygardenia.core.Parameter`, optional
        Rainfall water level correction coefficient (%) designed to compensate
        for any poor representativeness of observed rainfall data obtained from
        scattered meteorological stations. This correction is applied both to
        liquid and snow rainfall at all time steps.

        Should be optimized only when rainfall is poorly known (e.g. mountainous
        areas).
        
        Recommended inital value: 0%.
    
    Notes
    -----

    The PET correction coefficient also takes into account cultural factors
    defining maximum evaporation at a given vegetative stage.
    
    Examples
    --------

    To multiply the drainage area by 1.2 and to increase PET by 5% at all time
    steps:

    >>> area = Parameter(value=0.2)
    >>> pet = dict(value=5)
    >>> corrections = pg.CorrectionParameters(area=area, pet=pet)

    To optimize the correction coefficient of drainage area between 0.3 and 3:

    >>> area = Parameter(lower=0.3, upper=3, opti=True)
    """

    _computed_attributes = ("area", "pet", "rainfall")

    def __init__(
            self,
            area: ParameterType = None,
            pet: ParameterType = None,
            rainfall: ParameterType = None,
        ) -> None: 
        super().__init__()

        self.area: Parameter
        self.pet: Parameter
        self.rainfall: Parameter

        if area is not None:
            self.area = _build_type(area, Parameter)
        if pet is not None:
            self.pet = _build_type(pet, Parameter)
        if rainfall is not None:
            self.rainfall = _build_type(rainfall, Parameter)
    
    @property
    @wrap_property(Parameter)
    def area(self):
        return self._getArea()

    @area.setter
    def area(self, v):
        self._setArea(v)

    @property
    @wrap_property(Parameter)
    def pet(self):
        return self._getPet()

    @pet.setter
    def pet(self, v):
        self._setPet(v)

    @property
    @wrap_property(Parameter)
    def rainfall(self):
        return self._getRainfall()

    @rainfall.setter
    def rainfall(self, v):
        self._setRainfall(v)