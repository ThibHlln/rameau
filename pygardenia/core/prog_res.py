import pygardenia.wrappers.prog_res as wrapper
from pygardenia.core.base import _construct_type, _check_kwargs
import pygardenia as pg

class ProgressiveReservoir(wrapper.ProgressiveReservoir):
    def __new__(cls, **kwargs):
        return super().__new__(cls, **kwargs)

    def __init__(
            self,
            capacity: dict | pg.Parameter = None,
            pet_decrease: bool = None,
            **kwargs
        ):
        super().__init__()

        _check_kwargs(
            kwargs,
            ["capacity", "pet_decrease"]
        )

        if capacity is not None:
            self.capacity = _construct_type(capacity, pg.Parameter)

        if isinstance(pet_decrease, bool):
            self.pet_decrease = pet_decrease
