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
    