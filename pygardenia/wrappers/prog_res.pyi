from typing import Optional
import pygardenia as pg

class ProgressiveReservoir:
    """
    Progressive Reservoir.
    
    :param capacity: Defaults to None.
    :param pet_decrease: Defaults to False.
    """
    capacity: pg.Parameter
    pet_decrease: bool
    def __init__(
            self,
            capacity: Optional(dict | pg.Parameter) = None,
            pet_decrease: bool = False,
        ) -> None: ...
    