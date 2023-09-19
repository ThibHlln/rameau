from typing import Optional
import pygardenia as pg
from pydantic import BaseModel

class ThornthwaiteReservoir(BaseModel):
    """
    ThornwaiteReservoir Reservoir.
    
    :param capacity: Defaults to None.
    """
    capacity: Optional[dict | pg.Parameter] = None
    