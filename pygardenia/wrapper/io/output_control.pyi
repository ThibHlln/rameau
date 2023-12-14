from pygardenia.wrappers._base_wrapper_class import _BaseWrapperClass
import pygardenia.core as pg
import pandas as pd
import numpy as np

class OutputControl(_BaseWrapperClass):
    """
    OutputControl class.
    """
    def __init__(self) -> None:
        self.dates: pd.DatetimeIndex
        self.crit_gw: np.ndarray[float, float]
        self.crit_riv: np.ndarray[float, float]
        self.crit_opti_gw: np.ndarray[float, float]
        self.crit_opti_riv: np.ndarray[float, float]
        self.riverflow: pg.Output
        self.watertable: pg.Output
