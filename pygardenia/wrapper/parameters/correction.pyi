from pygardenia.wrappers._base_wrapper_class import _BaseWrapperClass
from typing import Optional
import pygardenia as pg

class Correction(_BaseWrapperClass):
    """
    Correction class.

    :param area: Correction factor for elementary watershed area (-).
    :param rainfall: Rainfall correction factor (%)
    :param pet: PET correction factor (%)
    """
    def __init__(
        self,
        area: Optional[dict | pg.Parameter] = None,
        rainfall: Optional[dict | pg.Parameter] = None,
        pet: Optional[dict | pg.Parameter] = None
    ) -> None:
        self.area: pg.Parameter
        self.rainfall: pg.Parameter
        self.pet: pg.Parameter
    