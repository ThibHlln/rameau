from typing import Optional
import pygardenia as pg
from pydantic import BaseModel

class SnowReservoir(BaseModel):
    """
    SnowReservoir class.

    :param retention:  Defaults to None.
    :param melting: Default to None.
    :param degreeday: Default to None.
    :param correction: Default to None
    """
    retention: Optional[dict | pg.Parameter] = None
    melting: Optional[dict | pg.Parameter] = None
    degreeday: Optional[dict | pg.Degreeday] = None
    correction: Optional[dict | pg.SnowCorrection] = None