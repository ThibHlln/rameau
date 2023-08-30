import pygardenia.wrappers.snow_correction as wrapper
from pygardenia.core.base import BaseParam
import pygardenia as pg

class SnowCorrection(BaseParam, wrapper.SnowCorrection):
    def __new__(cls, **kwargs):
        return super().__new__(cls, **kwargs)

    def __init__(
            self,
            rainfall: dict | pg.Parameter = None,
            pet: dict | pg.Parameter = None,
            temperature: dict | pg.Parameter = None,
            **kwargs
        ):
        super().__init__()

        self._construct_parameter(temperature, "temperature")
        self._construct_parameter(rainfall, "rainfall")
        self._construct_parameter(pet, "pet")