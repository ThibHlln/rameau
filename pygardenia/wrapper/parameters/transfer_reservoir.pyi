from typing import Optional
import pygardenia.core as pg
from pygardenia.wrappers._base_wrapper_class import _BaseWrapperClass

class TransferReservoir(_BaseWrapperClass):
    """
    Tranfser Reservoir.
    
    :param runsee: Defaults to None.
    :param halflife: Defaults to None.
    :param overflow: Defaults to None.
    """
    def __init__(
        self,
        runsee: Optional[dict | pg.Parameter] = None,
        halflife: Optional[dict | pg.Parameter] = None,
        overflow: Optional[dict | pg.Overflow] = None
    ) -> None:
        self.runsee: pg.Parameter
        self.halflife: pg.Parameter
        self.overflow: pg.Parameter