import pygardenia.wrappers.river as wrapper
from pygardenia.core.base import BaseParam
import pygardenia as pg

class River(BaseParam, wrapper.River):
    def __new__(cls, **kwargs):
        return super().__new__(cls, **kwargs)

    def __init__(
            self,
            area: dict | pg.Parameter = None,
            minimum_riverflow: dict | pg.Parameter = None,
            concentration: dict | pg.Parameter = None,
            propagation: dict | pg.Parameter = None,
            weight : int | float = None,
            **kwargs
        ):
        super().__init__()

        self._construct_parameter(area, "area")
        self._construct_parameter(minimum_riverflow, "minimum_riverflow")
        self._construct_parameter(concentration, "concentration")
        self._construct_parameter(propagation, "propagation")

        if isinstance(weight, (int, float)):
            self.weight = float(weight)