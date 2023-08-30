import pygardenia.wrappers.pumping as wrapper
from pygardenia.core.base import BaseParam
import pygardenia as pg

class Pumping(BaseParam, wrapper.Pumping):
    def __new__(cls, **kwargs):
        return super().__new__(cls, **kwargs)

    def __init__(
            self,
            river: dict | pg.PumpingReservoir = None,
            groundwater: dict | pg.PumpingReservoir = None,
            **kwargs
        ):
        super().__init__()

        self._construct_pumping_res(river, "river")
        self._construct_pumping_res(groundwater, "groundwater")

