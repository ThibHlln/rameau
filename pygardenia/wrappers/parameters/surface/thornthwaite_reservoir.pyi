from typing import Optional
import pygardenia as pg
from pygardenia.wrappers._base_wrapper_class import BaseWrapperClass

class ThornthwaiteReservoir(BaseWrapperClass):
    """
    ThornwaiteReservoir Reservoir.
    
    :param capacity: Defaults to None.
    """
    def __init__(
        self,
        capacity: Optional[dict | pg.Parameter] = None
    ) -> None:
        self.capacity: pg.Parameter
    