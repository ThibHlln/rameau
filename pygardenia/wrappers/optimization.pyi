from pygardenia.wrappers._base_wrapper_class import BaseWrapperClass
from datetime import datetime
from typing import Literal
from typing import Optional

class Optimization(BaseWrapperClass):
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
    def __init__(
        self,
        maxit: int = 0,
        cycles: int = 0,
        starting_date: datetime = None,
        ending_date: datetime = None,
        method: Literal["all", "strahler", "independent"] = "all",
        transformation: Optional[Literal["no", "square root", "inverse", "fifth root", "log"]] = None,
        objective_function: Literal["nse", "kge", "kge_2012"] = 'nse'
    ) -> None:
        self.maxit: int
        self.cycles: int
        self.starting_date: datetime
        self.ending_date: datetime
        self.method: str
        self.transformation: str
        self.objective_function: str