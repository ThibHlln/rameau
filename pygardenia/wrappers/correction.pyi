from typing import Optional
import pygardenia as pg
from pydantic import BaseModel

class Correction(BaseModel):
    """
    Correction class.

    :param area: Correction factor for elementary watershed area (-).
    :param rainfall: Rainfall correction factor (%)
    :param pet: PET correction factor (%)
    """
    area: Optional[dict | pg.Parameter] = None
    rainfall: Optional[dict | pg.Parameter] = None
    pet: Optional[dict | pg.Parameter] = None
    