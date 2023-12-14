from pygardenia.wrappers._base_wrapper_class import _BaseWrapperClass
from typing import Optional, Union, Literal, Any, List
import pygardenia.core as pg
import numpy as np
import pandas as pd

class Tree(_BaseWrapperClass):
    """
    Tree class.
    
    :param basins: Defaults to None.
    :param connection: Defaults to None.
    """
    def __init__(
        self,
        basins: Union[list[pg.Basin | dict],
            np.ndarray[pg.Basin | dict],
            dict[int:[pg.Basin | dict]]],
        connection: Optional(dict[int:int]) = None
    ) -> None:
        self.basins: np.ndarray[pg.Basin]
        self.nbasin: int
    def to_csv(self, path: str) -> None: ...
    @staticmethod
    def from_csv(
        path: str,
        basins: Union[list[pg.Basin | dict],
            np.ndarray[pg.Basin | dict],
            dict[int:[pg.Basin | dict]]] = None
    ) -> Tree: ...
    def get_parameter(
        self,
        parameter: str,
        basins: Optional[Union[int, float, str, list[Union[int, float, str]]]] = None,
        basin_id: Literal["id", "name"] = 'id'
    ) -> pd.Series: ...
    def set_parameter(
        self,
        parameter: str,
        value: Any,
        basins: Optional[Union[int, float, str, list[Union[int, float, str]]]] = None,
    ) -> None: ...