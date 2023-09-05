import pygardenia.wrappers.thorn_res as wrapper
from pygardenia.core.base import _construct_type, _check_kwargs
import pygardenia as pg

class ThornthwaiteReservoir(wrapper.ThornthwaiteReservoir):
    def __new__(cls, **kwargs):
        return super().__new__(cls, **kwargs)

    def __init__(
            self,
            capacity: dict | pg.Parameter = None,
            **kwargs
        ):
        super().__init__()

        _check_kwargs(
            kwargs,
            ["capacity"]
        )

        if capacity is not None:
            self.capacity = _construct_type(capacity, pg.Parameter)
