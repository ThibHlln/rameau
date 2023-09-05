import pandas as pd
import numpy as np
import pygardenia.wrappers.input as wrapper
from pygardenia.core.base import _check_kwargs

class Input(wrapper.Input):
    def __new__(cls, *args, **kwargs):
        return super().__new__(cls, **kwargs)

    def __init__(
            self,
            data: np.ndarray[int | float],
            dates: pd.DatetimeIndex = None,
            **kwargs
        ):
        super().__init__()
        
        _check_kwargs(
            kwargs,
            ["data", "dates"]
        )

        if isinstance(data, np.ndarray):
            self.data = data.astype(np.float32)
            self.nbasin = self.data.shape[1]
            self.ntimestep = self.data.shape[0]
        else:
            raise ValueError("Input constructor not properly called!")
        
        if dates is None:
            self.dates = pd.date_range(
                "1900-1-1", periods=self.ntimestep, freq="D"
            )
        else:
            self.dates = dates
        
        if self.dates.shape[0] != self.ntimestep:
            raise ValueError("Shapes mismatch.")

        
    
        