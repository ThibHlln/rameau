from pygardenia.wrappers._base_wrapper_class import BaseWrapperClass
from typing import Optional, Union
import pygardenia as pg
import numpy as np

class Tree(BaseWrapperClass):
    """
    Tree class.
    
    :param basins: Defaults to None.
    :param connection: Defaults to None.
    """
    def __init__(
        self,
        basins: Union[list[pg.Basin | dict],
            np.ndarray[pg.Basin | dict],
            dict[int:[pg.Basin | dict]]] = None,
        connection: Optional(dict[int:int]) = None
    ) -> None:
        self.basins: np.ndarray[pg.Basin]
        self.nbasin: int
    def to_csv(path: str) -> None: ...
    def from_csv(
        path: str,
        basins: Union[list[pg.Basin | dict],
            np.ndarray[pg.Basin | dict],
            dict[int:[pg.Basin | dict]]] = None
    ) -> Tree: ...