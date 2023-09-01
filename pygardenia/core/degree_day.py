import pygardenia.wrappers.degree_day as wrapper
from pygardenia.core.base import _construct_type
import pygardenia as pg

class Degreeday(wrapper.Degreeday):
    def __new__(cls, **kwargs):
        return super().__new__(cls, **kwargs)

    def __init__(
            self,
            coefficient: dict | pg.Parameter = None,
            temperature: dict | pg.Parameter = None,
            **kwargs
        ):
        super().__init__()

        if coefficient is not None:
            self.coefficient = _construct_type(coefficient, pg.Parameter)
        if temperature is not None:
            self.temperature = _construct_type(temperature, pg.Parameter)