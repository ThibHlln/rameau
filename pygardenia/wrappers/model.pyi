from pygardenia.wrappers._base_wrapper_class import BaseWrapperClass
from typing import Optional, Union, Literal
import pygardenia as pg
import numpy as np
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
        input_control: Union[dict, pg.InputControl],
        init_states: Optional[
            Union[
                Union[
                    list[Union[dict, pg.States]], np.ndarray[Union[dict, pg.States]],
                ],
                Union[dict, pg.StatesControl]
            ]
        ] = None,
        starting_date: datetime = None
    ) -> None:
        self.tree: pg.Tree
        self.input_control: pg.InputControl
        self.optimization: pg.Optimization
        self.forecast_options: pg.ForecastOptions
        self.ini_states: pg.StatesControl
        self.starting_date: datetime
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
        input_control: Optional[pg.InputControl] = None,
        year_members: Optional[np.ndarray[int]] = None,
        correction: Optional[Literal["no", "halflife"]] = None
    ) -> pg.ForecastSimulation: ...