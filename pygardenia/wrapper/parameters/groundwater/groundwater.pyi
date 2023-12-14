from pygardenia.wrappers._base_wrapper_class import _BaseWrapperClass
from typing import Optional, Union
import pygardenia.core as pg
import numpy as np

class Groundwater(_BaseWrapperClass):
    """
    Groundwater class.

    :param reservoir: List of groundwater reservoirs.
        Defaults to np.array[pygardenia.GroundwaterReservoir()] (a
        single groundwater reservoir)
    :param weight: Weight applied to groundwater level during
        optimiztion. Defaults to 1.
    :param baselevel: Base level optimized by regression. Default to None.
    :param watertable: Groundwater reservoir number corresponding to the
        observed groundwater level. Defaults to 1.
    :param storage: Store coefficient parameter. Defaults to None.
    """
    def __init__(
        self,
        weight : Optional[int | float] = 0,
        reservoir: Union[list[pg.GroundwaterReservoir | dict],
            np.ndarray[pg.GroundwaterReservoir | dict]] = np.ndarray[
                pg.GroundwaterReservoir()],
        baselevel: Optional[dict | pg.Parameter] = None,
        watertable: Optional[int |float] = 1,
        storage: Optional[dict | pg.Storage] = None,
        obslim: Union[list, np.ndarray] = [0.0, 0.0]
    ) -> None:
        self.weight: float
        self.reservoir: np.ndarray[pg.GroundwaterReservoir]
        self.baselevel: pg.Parameter
        self.watertable: int
        self.storage: pg.Parameter
        self.obslim: np.ndarray
    