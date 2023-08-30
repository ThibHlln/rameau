import pygardenia.wrappers.thorn_res as wrapper
from pygardenia.core.base import BaseParam
import pygardenia as pg

class ThornthwaiteReservoir(BaseParam, wrapper.ThornthwaiteReservoir):
    def __new__(cls, **kwargs):
        return super().__new__(cls, **kwargs)

    def __init__(
            self,
            capacity: dict | pg.Parameter = None,
            **kwargs
        ):
        super().__init__()

        self._construct_parameter(capacity, "capacity")
