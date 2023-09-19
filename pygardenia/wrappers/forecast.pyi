from typing import Optional, Union
import pygardenia as pg
from datetime import timedelta
from pydantic import BaseModel

class Forecast(BaseModel):
    """
    Forecast class.

    :param emission_date: Forecast emission date, defaults to None. 
        If None, emission date corresponds to the last time step
        of the simulation.
    :param scope: Forecast scope.
    """
    emission_date: Optional[dict | pg.Parameter] = None
    scope: Union[int, float] = timedelta(1)
    