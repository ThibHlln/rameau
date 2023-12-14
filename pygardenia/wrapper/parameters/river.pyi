from typing import Optional, Union
import pygardenia.core as pg
import numpy as np
from pygardenia.wrappers._base_wrapper_class import _BaseWrapperClass

class River(_BaseWrapperClass):
    """
    River class.
    
    :param area: Defaults to None.
    :param minimum_riverflow: Defaults to None.
    :param concentration: Defaults to None.
    :param propagation: Defaults to None.
    :param weight: Defaults to 1.
    """
    def __init__(
        self,
        area: Optional[dict | pg.Parameter] = None,
        minimum_riverflow: Optional[dict | pg.Parameter] = None,
        concentration: Optional[dict | pg.Parameter] = None,
        propagation: Optional[dict | pg.Parameter] = None,
        weight: float = 1,
        obslim: Union[list, np.ndarray] = [0.0, 0.0]
    ) -> None:
        self.area: pg.Parameter
        self.minimum_riverflow: pg.Parameter
        self.concentration: pg.Parameter
        self.propagation: pg.Parameter
        self.weight: float
        self.obslim: np.ndarray
    