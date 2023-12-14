from pygardenia.wrappers._base_wrapper_class import _BaseWrapperClass
from typing import Optional
import pygardenia.core as pg

class Degreeday:
    """
    Degreeday class.

    This class regroups the parameters required for the degree day snow model. A
    degree day model assumes that, for each 1°C over 0°C, a certain depth of
    snow (measured in millimetres water equivalent) will be melted.

    :param coefficient: Degree-day factor or melt coefficient (:math:`mm.°C^{-1}.day^{-1}`).
    :param temperature: Temperature threshold for snowmelt (°C).
    """
    def __init__(
        self,
        coefficient: Optional[dict | pg.Parameter] = None,
        temperature: Optional[dict | pg.Parameter] = None
    ) -> None:
        self.coefficient: pg.Parameter
        self.temperature: pg.Parameter
