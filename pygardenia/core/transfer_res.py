import pygardenia.wrappers.transfer_res as wrapper
from pygardenia.core.base import BaseParam
import pygardenia as pg

class TransferReservoir(BaseParam, wrapper.TransferReservoir):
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

        self._construct_parameter(runsee, "runsee")
        self._construct_parameter(halflife, "halflife")
        self._construct_overflow(overflow, "overflow")
