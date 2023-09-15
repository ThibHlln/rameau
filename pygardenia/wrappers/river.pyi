from typing import Optional
import pygardenia as pg

class River:
    """
    River class.
    
    :param area: Defaults to None.
    :param minimum_riverflow: Defaults to None.
    :param concentration: Defaults to None.
    :param propagation: Defaults to None.
    :param weight: Defaults to 1.
    """
    area: pg.Parameter
    minimum_riverflow: pg.Parameter
    concentration: pg.Parameter
    propagation: pg.Parameter
    weight: float
    def __init__(
            self,
            area: Optional(dict | pg.Parameter) = None,
            minimum_riverflow: Optional(dict | pg.Parameter) = None,
            concentration: Optional(dict | pg.Parameter) = None,
            propagation: Optional(dict | pg.Parameter) = None,
            weight : float = 1,
        ) -> None: ...
    