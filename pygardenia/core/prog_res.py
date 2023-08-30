import pygardenia.wrappers.prog_res as wrapper
from pygardenia.core.base import BaseParam
import pygardenia as pg

class ProgressiveReservoir(BaseParam, wrapper.ProgressiveReservoir):
    def __new__(cls, **kwargs):
        return super().__new__(cls, **kwargs)

    def __init__(
            self,
            capacity: dict | pg.Parameter = None,
            pet_decrease: bool = None,
            **kwargs
        ):
        super().__init__()

        self._construct_parameter(capacity, "capacity")
        if isinstance(pet_decrease, bool):
            self.pet_decrease = pet_decrease
