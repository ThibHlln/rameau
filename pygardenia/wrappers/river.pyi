from typing import Optional
import pygardenia as pg
from pydantic import BaseModel

class River(BaseModel):
    """
    River class.
    
    :param area: Defaults to None.
    :param minimum_riverflow: Defaults to None.
    :param concentration: Defaults to None.
    :param propagation: Defaults to None.
    :param weight: Defaults to 1.
    """
    area: Optional[dict | pg.Parameter] = None
    minimum_riverflow: Optional[dict | pg.Parameter] = None
    concentration: Optional[dict | pg.Parameter] = None
    propagation: Optional[dict | pg.Parameter] = None
    weight : float = 1
    