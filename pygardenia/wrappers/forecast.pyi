from typing import Optional, Union
import pygardenia as pg
from datetime import timedelta, datetime

class Forecast:
    """
    Forecast class.

    :param emission_date: Forecast emission date, defaults to None. 
        If None, emission date corresponds to the last time step
        of the simulation.
    :param scope: Forecast scope.
    """
    emission_date: datetime
    scope: timedelta 
    def __init__(
            self,
            emission_date: Optional[dict | pg.Parameter] = None,
            scope: Union[int, float] = timedelta(1)
        ) -> None: ...
    