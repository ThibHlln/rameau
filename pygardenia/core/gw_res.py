import pygardenia.wrappers.gw_res as wrapper
from pygardenia.core.base import _construct_type, _check_kwargs
import pygardenia as pg

class GroundwaterReservoir(wrapper.GroundwaterReservoir):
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

        _check_kwargs(
            kwargs,
            ["halflife_baseflow", "halflife_drainage", "exchanges", "overflow"]
        )

        if halflife_baseflow is not None:
            self.halflife_baseflow = _construct_type(halflife_baseflow, pg.Parameter)
        if halflife_drainage is not None:
            self.halflife_drainage = _construct_type(halflife_drainage, pg.Parameter)
        if exchanges is not None:
            self.exchanges = _construct_type(exchanges, pg.Parameter)
        if overflow is not None:
            self.overflow = _construct_type(overflow, pg.Overflow)
