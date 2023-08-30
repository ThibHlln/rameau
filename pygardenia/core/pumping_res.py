import pygardenia.wrappers.pumping_res as wrapper
from pygardenia.core.base import BaseParam
import pygardenia as pg

class PumpingReservoir(BaseParam, wrapper.PumpingReservoir):
    def __new__(cls, **kwargs):
        return super().__new__(cls, **kwargs)

    def __init__(
            self,
            coefficient: dict | pg.Parameter = None,
            halflife_rise: dict | pg.Parameter = None,
            halflife_fall: dict | pg.Parameter = None,
            **kwargs
        ):
        super().__init__()

        self._construct_parameter(coefficient, "coefficient")
        self._construct_parameter(halflife_rise, "halflife_rise")
        self._construct_parameter(halflife_fall, "halflife_fall")
