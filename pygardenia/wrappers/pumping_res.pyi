from pygardenia.wrappers._base_wrapper_class import BaseWrapperClass
from typing import Optional
import pygardenia as pg

class PumpingReservoir(BaseWrapperClass):
    """
    PumpingReservoir class.
    
    :param coefficient: Defaults to None.
    :param halflife_rise: Defaults to None.
    :param halflife_fall: Defaults to None.
    """
    def __init__(
        self,
        coefficient: Optional[dict | pg.Parameter] = None,
        halflife_rise: Optional[dict | pg.Parameter] = None,
        halflife_fall: Optional[dict | pg.Parameter] = None
    ) -> None:
        self.coefficient: pg.Parameter
        self.halflife_rise: pg.Parameter
        self.halflife_fall: pg.Parameter
    