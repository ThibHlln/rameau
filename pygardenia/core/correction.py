from pygardenia.wrapper import CCorrection
from pygardenia.core import Parameter
from pygardenia.core._utils import _build_type
from pygardenia.core._abstract_wrapper import AbstractWrapper
from typing import Optional, Union

class Correction(CCorrection, AbstractWrapper):
    _computed_attributes = ("area", "pet", "rainfall")
    def __init__(
            self,
            area: Optional[Union[dict, Parameter]] = None,
            pet: Optional[Union[dict, Parameter]] = None,
            rainfall: Optional[Union[dict, Parameter]] = None,
        ) -> None: 
        super().__init__()
        if area is not None:
            self.area = _build_type(area, Parameter)
        if pet is not None:
            self.pet = _build_type(pet, Parameter)
        if rainfall is not None:
            self.rainfall = _build_type(rainfall, Parameter)
    
    @property
    def area(self):
        return Parameter(**{key:getattr(self._area, key) for key in Parameter._computed_attributes})
    
    @area.setter
    def area(self, v):
        self._area = v