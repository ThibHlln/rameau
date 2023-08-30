import pygardenia.wrappers.degree_day as wrapper
from pygardenia.core.base import BaseParam
import pygardenia as pg

class Degreeday(BaseParam, wrapper.Degreeday):
    def __new__(cls, **kwargs):
        return super().__new__(cls, **kwargs)

    def __init__(
            self,
            coefficient: dict | pg.Parameter = None,
            temperature: dict | pg.Parameter = None,
            **kwargs
        ):
        super().__init__()

        self._construct_parameter(coefficient, "coefficient")
        self._construct_parameter(temperature, "temperature")