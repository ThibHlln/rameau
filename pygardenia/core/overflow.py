import pygardenia.wrappers.overflow as wrapper
from pygardenia.core.base import _construct_type, _check_kwargs
import pygardenia as pg

class Overflow(wrapper.Overflow):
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

        _check_kwargs(
            kwargs,
            ["threshold", "halflife", "loss"]
        )

        if threshold is not None:
            self.threshold = _construct_type(threshold, pg.Parameter)
        if halflife is not None:
            self.halflife = _construct_type(halflife, pg.Parameter)

        if isinstance(loss, str):
            self.loss = loss.encode("utf-8")