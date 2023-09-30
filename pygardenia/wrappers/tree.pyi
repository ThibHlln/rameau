from typing import Optional, Union
import pygardenia as pg
import numpy as np
from pydantic import BaseModel

class Tree(BaseModel):
    """
    Tree class.
    
    :param basins: Defaults to None.
    :param connection: Defaults to None.
    """
    basins: Union[list[pg.Basin | dict],
        np.ndarray[pg.Basin | dict],
        dict[int:[pg.Basin | dict]]] = None
    connection: Optional(dict[int:int]) = None
    def to_csv(path: str) -> None: ...
    def from_csv(
        path: str,
        basins: Union[list[pg.Basin | dict],
            np.ndarray[pg.Basin | dict],
            dict[int:[pg.Basin | dict]]] = None
    ) -> Tree: ...