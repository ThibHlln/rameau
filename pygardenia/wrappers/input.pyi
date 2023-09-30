import numpy as np
import pandas as pd
from pydantic import BaseModel
from typing import ClassVar
from numpy.typing import NDArray


class Input(BaseModel):
    """
    Input class.

    :param data: Default to empty array.
    :param dates: Default to None.
    """
    data: NDArray[np.float64]
    dates: pd.DatetimeIndex = None
    nbasin: ClassVar[int]
    ntimestep: ClassVar[int]