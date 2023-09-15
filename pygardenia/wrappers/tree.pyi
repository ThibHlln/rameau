from typing import Optional, Union
import pygardenia as pg
import numpy as np

class Tree:
    """
    Tree class.
    
    :param basins: Defaults to None.
    :param connection: Defaults to None.
    """
    basins: np.ndarray[pg.Basin]
    connection: dict[int:int]
    def __init__(
            self,
            basins: Union[list[pg.Basin | dict],
                np.ndarray[pg.Basin | dict],
                dict[int:[pg.Basin | dict]]] = None,
            connection: Optional(dict[int:int]) = None,
        ) -> None: ...