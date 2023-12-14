import pygardenia.core as pg
import pandas as pd
from pygardenia.wrappers._base_wrapper_class import _BaseWrapperClass
from typing import Literal

class Simulation(_BaseWrapperClass):
    """
    Simulation class.
    """
    def __init__(self) -> None:
        self.output_control: pg.OutputControl
        self.tree: pg.Tree
    def get_output(
        self,
        variable:Literal['riverflow', 'watertable'] = 'riverflow',
        basin_id:Literal['id', 'name'] = 'id'
    ) -> pd.DataFrame: ...
    def get_scores(
        self,
        variable:Literal['riverflow', 'watertable'] = 'riverflow',
        basin_id:Literal['id', 'name'] = 'id'
    ) -> pd.DataFrame: ...

class OptiSimulation(Simulation):
    """
    OptiSimulation class.
    """
    def __init__(self) -> None:
        self.optimization_options: pg.OptimizationOptions
    def get_opti_scores(
        self,
        variable:Literal['riverflow', 'watertable'] = 'riverflow',
        basin_id:Literal['id', 'name'] = 'id'
    ) -> pd.DataFrame: ...

class ForecastSimulation(OptiSimulation):
    """
    ForecastSimulation class.
    """
    def __init__(self) -> None:
        self.forecast_options: pg.ForecastOptions
        self.forecast_output_control: pg.ForecastOutputControl
    def get_forecast_output(
        self,
        variable:Literal['riverflow', 'watertable'] = 'riverflow',
        basin_id:Literal['id', 'name'] = 'id'
    ) -> pd.DataFrame: ...