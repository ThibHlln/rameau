from pygardenia.wrappers._base_wrapper_class import BaseWrapperClass
from typing import Optional
import pygardenia as pg

class SnowReservoir(BaseWrapperClass):
    """
    SnowReservoir class.

    :param retention:  Defaults to None.
    :param melting: Default to None.
    :param degreeday: Default to None.
    :param correction: Default to None
    """
    def __init__(
        self,
        retention: Optional[dict | pg.Parameter] = None,
        melting: Optional[dict | pg.Parameter] = None,
        degreeday: Optional[dict | pg.Degreeday] = None,
        correction: Optional[dict | pg.SnowCorrection] = None
    ) -> None:
        self.retention: pg.Parameter
        self.melting: pg.Parameter
        self.degreeday: pg.Parameter
        self.correction: pg.Parameter
