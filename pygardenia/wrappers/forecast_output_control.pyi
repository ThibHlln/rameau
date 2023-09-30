import pygardenia as pg
import pandas as pd
import numpy as np

class ForecastOutputControl:
    """
    ForecastOutputControl class.
    """
    dates: pd.DatetimeIndex
    riverflow: np.ndarray[pg.Output]
    watertable: np.ndarray[pg.Output]
