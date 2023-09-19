from typing import Optional
import pygardenia as pg
from pydantic import BaseModel

class PumpingReservoir(BaseModel):
    """
    PumpingReservoir class.
    
    :param coefficient: Defaults to None.
    :param halflife_rise: Defaults to None.
    :param halflife_fall: Defaults to None.
    """
    coefficient: Optional[dict | pg.Parameter] = None
    halflife_rise: Optional[dict | pg.Parameter] = None
    halflife_fall: Optional[dict | pg.Parameter] = None
    