import pygardenia.wrappers.correction as wrapper
from pygardenia.core.base import _construct_type, _check_kwargs
import pygardenia as pg

class Correction(wrapper.Correction):
    def __new__(cls, **kwargs):
        return super().__new__(cls, **kwargs)

    def __init__(
            self,
            area: dict | pg.Parameter = None,
            rainfall: dict | pg.Parameter = None,
            pet: dict | pg.Parameter = None,
            **kwargs
        ):
        super().__init__()

        _check_kwargs(
            kwargs,
            ["area", "rainfall", "pet"]
        )

        if area is not None:
            self.area = _construct_type(area, pg.Parameter)
        if rainfall is not None:
            self.rainfall = _construct_type(rainfall, pg.Parameter)
        if pet is not None:
            self.pet = _construct_type(pet, pg.Parameter)