from typing import Optional
import numpy as np

class Meteo:
    """
    Meteo class.

    :param zones: Default to None.
    :param weights: Default to None.
    """
    def __init__(
            self,
            zones: Optional(list[int | float] | np.ndarray[int | float]) = None,
            weights: Optional(list[int | float] | np.ndarray[int | float]) = None
        ) -> None:
        self.zones: np.ndarray[int]
        self.weights: np.ndarray[float]
    