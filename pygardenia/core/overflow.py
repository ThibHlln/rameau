import pygardenia.wrappers.overflow as wrapper
from pygardenia.core.base import BaseParam
import pygardenia as pg

class Overflow(BaseParam, wrapper.Overflow):
    def __new__(cls, **kwargs):
        return super().__new__(cls, **kwargs)

    def __init__(
            self,
            threshold: dict | pg.Parameter = None,
            halflife: dict | pg.Parameter = None,
            loss: str = None,
            **kwargs
        ):
        super().__init__()

        self._construct_parameter(threshold, "threshold")
        self._construct_parameter(halflife, "halflife")

        if isinstance(loss, str):
            self.loss = loss.encode("utf-8")