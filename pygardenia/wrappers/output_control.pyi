import pygardenia as pg
import pandas as pd
import numpy as np

class OutputControl:
    """
    OutputControl class.
    """
    dates: pd.DatetimeIndex
    crit_gw: np.ndarray[float, float]
    crit_riv: np.ndarray[float, float]
    crit_opti_gw: np.ndarray[float, float]
    crit_opti_riv: np.ndarray[float, float]
    riverflow: pg.Output
    watertable: pg.Output
