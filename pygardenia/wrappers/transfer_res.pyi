from typing import Optional
import pygardenia as pg
from pydantic import BaseModel

class TransferReservoir(BaseModel):
    """
    Tranfser Reservoir.
    
    :param runsee: Defaults to None.
    :param halflife: Defaults to None.
    :param overflow: Defaults to None.
    """
    runsee: Optional[dict | pg.Parameter] = None
    halflife: Optional[dict | pg.Parameter] = None
    overflow: Optional[dict | pg.Overflow] = None