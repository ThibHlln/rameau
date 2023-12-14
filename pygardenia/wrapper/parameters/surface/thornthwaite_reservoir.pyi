from typing import Optional
import pygardenia.core as pg
from pygardenia.wrappers._base_wrapper_class import _BaseWrapperClass

class ThornthwaiteReservoir(_BaseWrapperClass):
    """
    ThornwaiteReservoir Reservoir.
    
    :param capacity: Defaults to None.
    """
    def __init__(
        self,
        capacity: Optional[dict | pg.Parameter] = None
    ) -> None:
        self.capacity: pg.Parameter
    