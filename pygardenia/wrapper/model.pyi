from pygardenia.wrappers._base_wrapper_class import _BaseWrapperClass
from typing import Optional, Union, Literal
import pygardenia.core as pg
import numpy as np
import pandas as pd
import datetime

class Model(_BaseWrapperClass):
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
        simulation_options: Optional[Union[dict, pg.SimulationOptions]] = None
    ) -> None:
        self.tree: pg.Tree
        self.input_control: pg.InputControl
        self.optimization_options: pg.OptimizationOptions
        self.forecast_options: pg.ForecastOptions
        self.simulation_options: pg.SimulationOptions
        self.init_states: pg.StatesControl
    @staticmethod
    def from_toml(path: str) -> pg.Model: ...
    def to_toml(
        self,
        path: str,
        tree: Optional[pg.Tree] = None,
    ) -> None: ...
    
    def run_simulation(self) -> pg.Simulation: ...
    def run_optimization(
        self,
        maxit: int = 0,
        starting_date: datetime.datetime = None,
        ending_date: datetime.datetime = None,
        method: Literal["all", "strahler", "independent"] = "all",
        transformation: Optional[Literal["no", "square root", "inverse", "fifth root", "log"]] = None,
        objective_function: Literal["nse", "kge", "kge_2012"] = 'nse',
        selected_basins: Optional[Union[list[int], np.ndarray[int]]] = None
    ) -> pg.OptiSimulation: ...
    def run_forecast(
        self,
        emission_date: Optional[datetime.datetime] = None,
        scope: Union[int, float] = datetime.timedelta(1),
        year_members: Optional[np.ndarray[int]] = None,
        correction: Optional[Literal["no", "halflife"]] = None,
        pumping_date: Optional[datetime.datetime] = None,
        quantiles_output: bool = False,
        quantiles: Optional[Union[np.ndarray[int], list[int]]] = np.ndarray([10, 20, 50, 80, 90]),
        norain=False
    ) -> pg.ForecastSimulation: ...
    def get_input(self,
        variable: str,
        basin_id:str
        ) -> pd.DataFrame: ...