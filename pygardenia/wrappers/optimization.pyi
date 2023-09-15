from typing import Optional, Union
import pygardenia as pg
from datetime import timedelta, datetime

class Optimization:
    """
    Forecast class.

    :param maxit: Defaults to 0.
    :param cycles: Defaults to 0. 
    :param starting_date: Defaults to None.
    :param ending_date: Defaults to None. 
    :param method: Defaults to 'all'. 
    :param transformation: Defaults to 'no'.
    :param objective_function:  Defaults to 'nse'.
    """
    maxit: int
    cycles: int
    starting_date: datetime
    ending_date: datetime
    method: str
    transformation: str
    objective_function: str
    def __init__(
            self,
            maxit: int = 0,
            cycles: int = 0,
            starting_date: datetime = None,
            ending_date: datetime = None,
            method: str = "all",
            transformation: str = "no",
            objective_function: str = "nse",
        ) -> None: ...