from typing import Optional
import pygardenia as pg
from pydantic import BaseModel

class ProgressiveReservoir(BaseModel):
    """
    Progressive Reservoir.
    
    :param capacity: Defaults to None.
    :param pet_decrease: Defaults to False.
    """
    capacity: Optional[dict | pg.Parameter] = None,
    pet_decrease: bool = False,
    