from pygardenia.wrappers._base_wrapper_class import BaseWrapperClass
from typing import Optional
import pygardenia as pg
from pydantic import BaseModel

class ProgressiveReservoir(BaseWrapperClass):
    """
    Progressive Reservoir.
    
    :param capacity: Defaults to None.
    :param pet_decrease: Defaults to False.
    """
    def __init__(
        self,
        capacity: Optional[dict | pg.Parameter] = None,
        pet_decrease: bool = False
    ) -> None:
        self.capacity: pg.Parameter
        self.pet_decrease: bool
    