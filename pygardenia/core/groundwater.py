import pygardenia.wrappers.groundwater as wrapper
from pygardenia.core.base import BaseParam
import pygardenia as pg
import numpy as np

class Groundwater(BaseParam, wrapper.Groundwater):
    def __new__(cls, **kwargs):
        return super().__new__(cls, **kwargs)

    def __init__(
            self,
            reservoir: list[pg.GroundwaterReservoir | dict] |
                np.ndarray[pg.GroundwaterReservoir | dict],
            weight : int | float = None,
            baselevel: dict | pg.Parameter = None,
            watertable: dict | pg.Parameter = None,
            storage: dict | pg.Storage = None,
            **kwargs
        ):
        super().__init__()

        self._construct_parameter(baselevel, "baselevel")
        self._construct_parameter(watertable, "watertable")
        self._construct_storage(storage, "storage")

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
            if self.reservoir.size == 0:
                raise ValueError("Empty numpy.ndarray not allowed!")
            for i, res in enumerate(reservoir):
                if isinstance(res, dict):
                    reservoir[i] = pg.GroundwaterReservoir(**res)
            self.reservoir = reservoir
        else:
            raise ValueError("Input constructor not properly called!")
        