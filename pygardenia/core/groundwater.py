import pygardenia.wrappers.groundwater as wrapper
from pygardenia.core.base import _construct_type, _check_kwargs
import pygardenia as pg
import numpy as np

class Groundwater(wrapper.Groundwater):
    def __new__(cls, **kwargs):
        return super().__new__(cls, **kwargs)

    def __init__(
            self,
            reservoir: list[pg.GroundwaterReservoir | dict] |
                np.ndarray[pg.GroundwaterReservoir | dict] = None,
            weight : int | float = None,
            baselevel: dict | pg.Parameter = None,
            watertable: int |float = None,
            storage: dict | pg.Storage = None,
            **kwargs
        ):
        super().__init__()

        _check_kwargs(
            kwargs,
            ["reservoir", "weight", "baselevel", "watertable", "storage"]
        )

        if baselevel is not None:
            self.baselevel = _construct_type(baselevel, pg.Parameter)
        if storage is not None:
            self.storage = _construct_type(storage, pg.Storage)
        if watertable is not None:
            self.watertable = int(watertable)

        if isinstance(weight, (int, float)):
            self.weight = float(weight)
        
        if isinstance(reservoir, list):
            if not bool(reservoir):
                raise ValueError("Empty list not allowed!")
            for i, res in enumerate(reservoir):
                if isinstance(res, dict):
                    reservoir[i] = pg.GroundwaterReservoir(**res)
            self.reservoir = np.array(reservoir)
        elif isinstance(reservoir, np.ndarray):
            if reservoir.size == 0:
                raise ValueError("Empty numpy.ndarray not allowed!")
            for i, res in enumerate(reservoir):
                if isinstance(res, dict):
                    reservoir[i] = pg.GroundwaterReservoir(**res)
            self.reservoir = reservoir
        else:
            self.reservoir = np.array(pg.GroundwaterReservoir())
        
        if self.watertable > len(reservoir) or self.watertable <= 0:
            raise ValueError("Inconsistent value of watertable reservoir")
        