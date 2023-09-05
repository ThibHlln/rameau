import pygardenia.wrappers.optimization as wrapper
from pygardenia.core.base import _check_kwargs
import datetime

class Optimization(wrapper.Optimization):
    def __new__(cls, **kwargs):
        return super().__new__(cls, **kwargs)

    def __init__(
            self,
            maxit: int | float = 0,
            cycles: int | float = 0,
            starting_date: datetime.datetime = None,
            ending_date: datetime.datetime = None,
            method: str = "all",
            transformation: str = "no",
            objective_function: str = "nse",
            **kwargs
        ):
        super().__init__()

        _check_kwargs(
            kwargs,
            [
                "maxit", "cycles", "starting_date", "ending_date", 
                "transformation", "method", "objective_function"
            ]
        )

        self.maxit = int(maxit)
        self.cycles = int(cycles)
        self.starting_date = starting_date
        self.ending_date = ending_date

        if transformation not in ["no", "square root", "inverse", "fifth root", "log"]:
            raise ValueError("Incorrect value for transformation argument.")
        self.transformation = transformation.encode("utf-8")

        if method not in ["all", "strahler", "independent"]:
            raise ValueError("Incorrect value for method argument.")
        self.method = method.encode("utf-8")

        if objective_function not in ["nse", "kge", "kge_2012"]:
            raise ValueError("Incorrect value for objective_function argument.")
        self.objective_function = objective_function.encode("utf-8")
