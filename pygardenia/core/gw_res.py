import pygardenia.wrappers.gw_res as wrapper
from pygardenia.core.base import BaseParam
import pygardenia as pg

class GroundwaterReservoir(BaseParam, wrapper.GroundwaterReservoir):
    def __new__(cls, **kwargs):
        return super().__new__(cls, **kwargs)

    def __init__(
            self,
            halflife_baseflow: dict | pg.Parameter = None,
            halflife_drainage: dict | pg.Parameter = None,
            exchanges: dict | pg.Parameter = None,
            overflow: dict | pg.Overflow = None,
            **kwargs
        ):
        super().__init__()

        self._construct_parameter(halflife_baseflow, "halflife_baseflow")
        self._construct_parameter(halflife_drainage, "halflife_drainage")
        self._construct_parameter(exchanges, "exchanges")
        self._construct_overflow(overflow, "overflow")
