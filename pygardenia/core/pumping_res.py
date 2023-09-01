import pygardenia.wrappers.pumping_res as wrapper
from pygardenia.core.base import _construct_type
import pygardenia as pg

class PumpingReservoir(wrapper.PumpingReservoir):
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

        if coefficient is not None:
            self.coefficient = _construct_type(coefficient, pg.Parameter)
        if halflife_rise is not None:
            self.halflife_rise = _construct_type(halflife_rise, pg.Parameter)
        if halflife_fall is not None:
            self.halflife_fall = _construct_type(halflife_fall, pg.Parameter)
