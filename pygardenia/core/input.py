import pandas as pd
import numpy as np
import pygardenia.wrappers.input as winput

class Input(winput.Input):
    def __new__(cls, *args, **kwargs):
        return super().__new__(cls, **kwargs)

    def __init__(
            self,
            data: np.ndarray,
            dates: None | pd.DatetimeIndex = None,
            **kwargs
        ):
        super().__init__()
        
        if isinstance(data, np.ndarray):
            self.data = data
            self.nbasin = self.data.shape[1]
            self.ntimestep = self.data.shape[0]
        else:
            raise ValueError("Input constructor not properly called!")
        
        if dates is None:
            self.dates = pd.date_range(
                "1900-1-1", periods=self.ntimestep, freq="D"
            )
        else:
            if isinstance(dates, pd.DatetimeIndex):
                self.dates = dates
            else:
                raise TypeError(
                    "dates must be a pandas.DatetimeIndex."
                )
        
        if self.dates.shape[0] != self.ntimestep:
            raise ValueError("Shapes mismatch.")

        
    
        