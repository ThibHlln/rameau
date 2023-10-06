from pygardenia.wrappers._base_wrapper_class import BaseWrapperClass
from typing import Optional, Union, Literal
import pygardenia as pg
import datetime

class Model(BaseWrapperClass):
    """
    Model class.

    :param tree: Basin tree. Required.
    :param input_control: Data inputs. Required.
    """
    def __init__(
        self,
        tree: Union[dict, pg.Tree],
        input_control: Union[dict, pg.InputControl]
    ) -> None:
        self.tree: pg.Tree
        self.input_control: pg.InputControl
        self.optimization: pg.Optimization
        self.forecast: pg.Forecast
    @staticmethod
    def from_toml(path: str) -> pg.Model: ...
    def to_toml(
        self,
        path: str,
        name: str,
        tree: pg.Tree,
        encoding: str = 'utf-8'
    ) -> None: ...
    
    def run_simulation(self, name: str) -> pg.Simulation: ...
    def run_optimization(
        self,
        name: str,
        maxit: int = 0,
        cycles: int = 0,
        starting_date: datetime.datetime = None,
        ending_date: datetime.datetime = None,
        method: Literal["all", "strahler", "independent"] = "all",
        transformation: Optional[Literal["no", "square root", "inverse", "fifth root", "log"]] = None,
        objective_function: Literal["nse", "kge", "kge_2012"] = 'nse'
    ) -> pg.OptiSimulation: ...
    def run_forecast(
        self,
        name: str,
        emission_date: Optional[datetime.datetime] = None,
        scope: Union[int, float] = datetime.timedelta(1),
        input_format: Optional[Union[dict, pg.InputFormat]] = None,
        files: Optional[Union[dict, pg.Files]] = None
    ) -> pg.ForecastSimulation: ...