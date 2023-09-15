from typing import Optional, Union
import pygardenia as pg

class Model:
    """
    Model class.

    :param tree:
    :param input_control:
    :param opt: Default to None.
    :param forecast: Default to None.
    """
    def __init__(
            self,
            tree: Union[dict, pg.Tree],
            input_control: Union[dict, pg.InputControl],
            opt: Optional[dict | pg.Optimization] = None,
            forecast: Optional[dict | pg.Forecast] = None,
        ) -> None:
        self.tree: pg.Tree
        self.input_control: pg.InputControl
        self.opt: pg.Optimization
        self.forecast: pg.Forecast
    