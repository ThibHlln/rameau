import pygardenia.wrappers.pumping as wrapper
from pygardenia.core.base import _construct_type, _check_kwargs
import pygardenia as pg

class Pumping(wrapper.Pumping):
    def __new__(cls, **kwargs):
        return super().__new__(cls, **kwargs)

    def __init__(
            self,
            river: dict | pg.PumpingReservoir = None,
            groundwater: dict | pg.PumpingReservoir = None,
            **kwargs
        ):
        super().__init__()

        _check_kwargs(
            kwargs,
            ["river", "groundwater"]
        )

        if river is not None:
            self.river = _construct_type(river, pg.PumpingReservoir)
        if groundwater is not None:
            self.groundwater = _construct_type(groundwater, pg.PumpingReservoir)

