from typing import Optional
import pygardenia as pg
from pydantic import BaseModel

class Storage(BaseModel):
    """
    Storage class.

    :param coefficient: Storage coefficient parameter. Defaults to None.
    :param regression: True for optimizing the storage coefficient
        through regression rather than by boundary-based optimization.
        Default to True.
    """
    coefficient: Optional[dict | pg.Parameter] = None
    regression: bool = True