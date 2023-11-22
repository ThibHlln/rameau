from pygardenia.wrappers._base_wrapper_class import _BaseWrapperClass
from typing import Union
import numpy as np

class Meteo(_BaseWrapperClass):
    """
    Meteo class.

    :param zones: Default to None.
    :param weights: Default to None.
    """
    def __init__(
        self,
        zones: Union[list[int | float],  np.ndarray[int | float]] ,
        weights: Union[list[int | float], np.ndarray[int | float]]
    ) -> None:
        self.zones: np.ndarray[int]
        self.weights = np.ndarray[float]