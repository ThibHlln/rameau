import pygardenia.wrappers.meteo as wrapper
import pygardenia as pg
import numpy as np

class Meteo(wrapper.Meteo):
    def __new__(cls, **kwargs):
        return super().__new__(cls, **kwargs)

    def __init__(
            self,
            zones: list[int | float] | np.ndarray[int | float] = None,
            weights: list[int | float] | np.ndarray[int | float] = None,
            **kwargs
        ):
        super().__init__()

        if isinstance(zones, list):
            self.zones = np.array(zones).astype(np.int32)
        elif isinstance(zones, np.ndarray):
            self.zones = zones.astype(np.int32)

        if isinstance(weights, list):
            self.weights = np.array(weights).astype(np.float32)
        elif isinstance(weights, np.ndarray):
            self.weights = weights.astype(np.float32)

