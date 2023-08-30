import pygardenia.wrappers.correction as wrapper
from pygardenia.core.base import BaseParam
import pygardenia as pg

class Correction(BaseParam, wrapper.Correction):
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

        self._construct_parameter(area, "area")
        self._construct_parameter(rainfall, "rainfall")
        self._construct_parameter(pet, "pet")