from pygardenia.wrappers._base_wrapper_class import BaseWrapperClass
from typing import Optional, Union
import pygardenia as pg

class ForecastParameters(BaseWrapperClass):
    """
    ForecastParameters class.
    
    :param river: Defaults to None.
    :param groundwater: Defaults to None.
    """
    def __init__(
        self,
        river: Optional[Union[dict, pg.ForecastCorrection]] = None,
        groundwater: Optional[Union[dict, pg.ForecastCorrection]] = None
    ) -> None:
        self.river: pg.ForecastCorrection
        self.groundwater: pg.ForecastCorrection
    