from pygardenia.wrappers._base_wrapper_class import _BaseWrapperClass
from typing import Optional
import pygardenia.core as pg

class Pumping(_BaseWrapperClass):
    """
    Pumping class.
    
    :param river: Defaults to None.
    :param groundwater: Defaults to None.
    """
    def __init__(
        self,
        river: Optional[dict | pg.PumpingReservoir] = None,
        groundwater: Optional[dict | pg.PumpingReservoir] = None
    ) -> None:
        self.river: pg.PumpingReservoir
        self.groundwater: pg.PumpingReservoir
    