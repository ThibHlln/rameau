from typing import Union
import numpy as np
from pydantic import BaseModel

class Meteo(BaseModel):
    """
    Meteo class.

    :param zones: Default to None.
    :param weights: Default to None.
    """
    zones: Union[list[int | float],  np.ndarray[int | float]] 
    weights: Union[list[int | float], np.ndarray[int | float]]