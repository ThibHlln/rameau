import pygardenia.wrappers.river as wrapper
import pygardenia as pg

class River(wrapper.River):
    def __new__(cls, **kwargs):
        return super().__new__(cls, **kwargs)

    def __init__(
            self,
            area: dict | pg.Parameter,
            weight : int | float,
        ):
        super().__init__()

        if isinstance(area, dict):
            self.area = pg.Parameter(**area)
        else:
            self.area = area
        self.weight = float(weight)