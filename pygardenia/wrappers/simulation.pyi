import pygardenia as pg

class Simulation:
    """
    Simulation class.
    """
    output_control: pg.OutputControl
    tree: pg.Tree
    name: str

class OptiSimulation:
    """
    OptiSimulation class.
    """
    output_control: pg.OutputControl
    tree: pg.Tree
    name: str

class ForecastSimulation:
    """
    ForecastSimulation class.
    """
    forecast_output_control: pg.ForecastOutputControl
    output_control: pg.OutputControl
    tree: pg.Tree
    name: str