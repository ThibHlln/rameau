from typing import Union
import numpy as np
from pygardenia.wrappers._base_wrapper_class import _BaseWrapperClass
import pygardenia.core as pg

class StatesControl(_BaseWrapperClass):
    """
    River class.
    
    :param states: Required. Default to np.array([pg.States()])
    """
    def __init__(
        self,
        states: Union[list[Union[pg.States, dict]], np.ndarray[Union[pg.States, dict]]] = np.array([pg.States()])
    ) -> None:
        self.states = np.ndarray([pg.States])
    @staticmethod
    def from_file(
        path: str
    ) -> pg.StatesControl: ...
    