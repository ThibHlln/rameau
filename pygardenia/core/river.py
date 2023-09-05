import pygardenia.wrappers.river as wrapper
from pygardenia.core.base import _construct_type, _check_kwargs
import pygardenia as pg

class River(wrapper.River):
    def __new__(cls, **kwargs):
        return super().__new__(cls, **kwargs)

    def __init__(
            self,
            area: dict | pg.Parameter = None,
            minimum_riverflow: dict | pg.Parameter = None,
            concentration: dict | pg.Parameter = None,
            propagation: dict | pg.Parameter = None,
            weight : int | float = None,
            **kwargs
        ):
        super().__init__()

        _check_kwargs(
            kwargs,
            ["area", "minimum_riverflow", "concentration", "propagation"]
        )

        if area is not None:
            self.area = _construct_type(area, pg.Parameter)
        if minimum_riverflow is not None:
            self.minimum_riverflow = _construct_type(minimum_riverflow, pg.Parameter)
        if concentration is not None:
            self.concentration = _construct_type(concentration, pg.Parameter)
        if propagation is not None:
            self.propagation = _construct_type(propagation, pg.Parameter)

        if isinstance(weight, (int, float)):
            self.weight = float(weight)