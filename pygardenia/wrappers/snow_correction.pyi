from typing import Optional
from pydantic import BaseModel
import pygardenia as pg

class SnowCorrection(BaseModel):
    """
    SnowCorrection class.

    :param rainfall:  Defaults to None.
    :param pet: Default to None.
    :param temperature: Default to None.
    """
    rainfall: Optional[dict | pg.Parameter] = None
    pet: Optional[dict | pg.Parameter] = None
    temperature: Optional[dict | pg.Parameter] = None