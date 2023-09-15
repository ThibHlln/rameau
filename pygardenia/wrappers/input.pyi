import numpy as np
import pandas as pd

class Input:
    """
    Input class.

    :param data: Default to empty array.
    :param dates: Default to None.
    """
    def __init__(
            self,
            data: np.ndarray[float] = np.array([[]]),
            dates: pd.DatetimeIndex = None,
        ) -> None:
        self.data: np.ndarray[float]
        self.dates: pd.DatetimeIndex
    