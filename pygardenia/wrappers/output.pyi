import pandas as pd
import numpy as np

class Output:
    """
    OutputControl class.
    """
    dates: pd.DatetimeIndex
    data: np.ndarray[float, float]
