import pygardenia.wrappers.transfer_res as wrapper
from pygardenia.core.base import _construct_type, _check_kwargs
import pygardenia as pg

class TransferReservoir(wrapper.TransferReservoir):
    def __new__(cls, **kwargs):
        return super().__new__(cls, **kwargs)

    def __init__(
            self,
            runsee: dict | pg.Parameter = None,
            halflife: dict | pg.Parameter = None,
            overflow: dict | pg.Overflow = None,
            **kwargs
        ):
        super().__init__()

        _check_kwargs(
            kwargs,
            ["runsee", "halflife", "overflow"]
        )

        if runsee is not None:
            self.runsee = _construct_type(runsee, pg.Parameter)
        if halflife is not None:
            self.halflife = _construct_type(halflife, pg.Parameter)
        if overflow is not None:
            self.overflow = _construct_type(overflow, pg.Overflow)
