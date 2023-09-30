from typing import Optional, Union
from datetime import timedelta, datetime
from pydantic import BaseModel
import pygardenia as pg

class Forecast(BaseModel):
    """
    Forecast class.

    :param emission_date: Forecast emission date, defaults to None. 
        If None, emission date corresponds to the last time step
        of the simulation.
    :param scope: Forecast scope.
    """
    emission_date: Optional[datetime] = None
    scope: Union[int, float] = timedelta(1)
    input_format: Optional[Union[dict, pg.InputFormat]] = None
    files: Optional[Union[dict, pg.Files]] = None
    