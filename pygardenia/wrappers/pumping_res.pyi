from typing import Optional
import pygardenia as pg

class PumpingReservoir:
    """
    PumpingReservoir class.
    
    :param coefficient: Defaults to None.
    :param halflife_rise: Defaults to None.
    :param halflife_fall: Defaults to None.
    """
    coefficient: pg.Parameter
    halflife_rise: pg.Parameter
    halflife_fall: pg.Parameter
    def __init__(
            self,
            coefficient: Optional(dict | pg.Parameter) = None,
            halflife_rise: Optional(dict | pg.Parameter) = None,
            halflife_fall: Optional(dict | pg.Parameter) = None
        ) -> None: ...
    