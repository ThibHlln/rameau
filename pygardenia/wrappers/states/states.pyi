from typing import Union
import numpy as np
from pygardenia.wrappers._base_wrapper_class import _BaseWrapperClass

class States(_BaseWrapperClass):
    """
    River class.
    
    :param h_thornthwaite: Defaults to 0.0
    :param h_progressive: Defaults to 0.0
    :param h_transfer: Defaults to 0.0
    :param h_snow: Defaults to 0.0
    :param r_snow: Defaults to 0.0
    :param h_groundwater: Defaults to np.array([0.0])
    """
    def __init__(
        self,
        h_thornthwaite: float = 0.0,
        h_progressive: float = 0.0,
        h_transfer: float = 0.0,
        h_snow: float = 0.0,
        r_snow: float = 0.0,
        h_groundwater: Union[list[float], np.ndarray[float]] = np.array([0.0])
    ) -> None:
        self.h_thornthwaite: float
        self.h_progressive: float
        self.h_transfer: float
        self.h_snow: float
        self.r_snow: float
        self.h_groundwater: np.ndarray[float]
    