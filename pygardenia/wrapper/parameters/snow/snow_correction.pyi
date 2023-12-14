from typing import Optional
import pygardenia.core as pg
from pygardenia.wrappers._base_wrapper_class import _BaseWrapperClass

class SnowCorrection(_BaseWrapperClass):
    """
    SnowCorrection class.

    :param rainfall:  Defaults to None.
    :param pet: Default to None.
    :param temperature: Default to None.
    """
    def __init__(
        self,
        rainfall: Optional[dict | pg.Parameter] = None,
        pet: Optional[dict | pg.Parameter] = None,
        temperature: Optional[dict | pg.Parameter] = None
    ) -> None:
        self.rainfall: pg.Parameter
        self.pet: pg.Parameter
        self.temperature: pg.Parameter