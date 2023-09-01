import pygardenia.wrappers.snow_correction as wrapper
from pygardenia.core.base import _construct_type
import pygardenia as pg

class SnowCorrection(wrapper.SnowCorrection):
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

        if rainfall is not None:
            self.rainfall = _construct_type(rainfall, pg.Parameter)
        if temperature is not None:
            self.temperature = _construct_type(temperature, pg.Parameter)
        if pet is not None:
            self.pet = _construct_type(pet, pg.Parameter)