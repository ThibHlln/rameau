from typing import Optional, Union, Literal, ClassVar
import pygardenia as pg
from pydantic import BaseModel
import datetime

class Model(BaseModel):
    """
    Model class.

    :param tree: Basin tree.
    :param input_control:
    :param opt: Default to None.
    :param forecast: Default to None.
    """
    tree: Union[dict, pg.Tree]
    input_control: Union[dict, pg.InputControl]
    optimization: ClassVar[pg.Optimization]
    forecast: ClassVar[pg.Forecast]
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
            objective_function: Literal["nse", "kge", "kge_2012"] = 'nse',
            ) -> pg.Simulation: ...
    def run_forecast(
            self,
            name: str,
            emission_date: Optional[datetime.datetime] = None,
            scope: Union[int, float] = datetime.timedelta(1),
            input_format: Optional[Union[dict, pg.InputFormat]] = None,
            files: Optional[Union[dict, pg.Files]] = None,
            ) -> pg.Simulation: ...
    def to_toml(
            self,
            path: str,
            name: str,
            tree: pg.Tree,
            encoding: str = 'utf-8'
        ) -> None: ...
    