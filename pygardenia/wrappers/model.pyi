from typing import Optional, Union
import pygardenia as pg

class Model:
    """
    Model class.

    :param tree: Basin tree.
    :param input_control:
    :param opt: Default to None.
    :param forecast: Default to None.
    """
    tree: pg.Tree
    input_control: pg.InputControl
    opt: pg.Optimization
    forecast: pg.Forecast
    def __init__(
            self,
            tree: Union[dict, pg.Tree],
            input_control: Union[dict, pg.InputControl],
            opt: Optional[dict | pg.Optimization] = None,
            forecast: Optional[dict | pg.Forecast] = None,
        ) -> None: ...
    def run_optimization(self, name: str) -> pg.Simulation: ...
    def run_simulation(self, name: str) -> pg.Simulation: ...
    def run_forecast(self, name: str) -> pg.Simulation: ...
    def dump_to_toml(
            self,
            path: str,
            name: str,
            tree: pg.Tree,
            encoding: str = 'utf-8'
        ) -> None: ...
    