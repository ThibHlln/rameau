import pygardenia as pg
from pygardenia.wrappers._base_wrapper_class import BaseWrapperClass

class Simulation(BaseWrapperClass):
    """
    Simulation class.
    """
    def __init__(self) -> None:
        self.output_control: pg.OutputControl
        self.tree: pg.Tree
        self.name: str

class OptiSimulation(Simulation):
    """
    OptiSimulation class.
    """
    def __init__(self) -> None:
        self.optimization: pg.Optimization

class ForecastSimulation(OptiSimulation):
    """
    ForecastSimulation class.
    """
    def __init__(self) -> None:
        self.forecast_options: pg.ForecastOptions
        self.forecast_output_control: pg.ForecastOutputControl