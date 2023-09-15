from typing import Optional
import pygardenia as pg

class ThornthwaiteReservoir:
    """
    ThornwaiteReservoir Reservoir.
    
    :param capacity: Defaults to None.
    """
    capacity: pg.Parameter
    def __init__(
            self,
            capacity: Optional(dict | pg.Parameter) = None,
        ) -> None: ...
    