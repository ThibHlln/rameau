from pygardenia.wrappers._base_wrapper_class import _BaseWrapperClass
from datetime import datetime
from typing import Optional, Union
import pygardenia.core as pg

class SimulationOptions(_BaseWrapperClass):
    """
    Forecast class.

    :param name: Defaults to "simulation". 
    :param starting_date: Defaults to None.
    :param spinup_options: Defaults to None.
    """
    def __init__(
        self,
        name: str = 'simulation',
        starting_date: Optional[datetime] = None,
        spinup_options: Optional[Union[dict, pg.SpinupOptions]] = None,
    ) -> None:
        self.name: str
        self.starting_date: datetime
        self.spinup_options: pg.SpinupOptions