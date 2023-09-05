import pygardenia.wrappers.tree as wrapper
import pygardenia as pg
import numpy as np
from pygardenia.core.base import _check_kwargs

class Tree(wrapper.Tree):
    def __new__(cls, **kwargs):
        return super().__new__(cls, **kwargs)

    def __init__(
            self,
            basins: list[pg.Basin | dict] |
                np.ndarray[pg.Basin | dict] |
                dict[int:[pg.Basin | dict]],
            connection: dict[int:int] = None,
            **kwargs
        ):
        super().__init__()

        _check_kwargs(
            kwargs,
            ["basins", "connection"]
        )

        if len(basins) == 1 and connection is None:
            connection = {1:0}
        elif len(basins) > 1 and connection is None:
            raise ValueError("Connection keyword required.")
        
        if len(connection) != len(basins):
            raise ValueError("Mismatched size between basins and connection.")
        
        if isinstance(basins, list):
            if not bool(basins):
                raise ValueError("Empty list not allowed!")
            for i, res in enumerate(basins):
                if isinstance(res, dict):
                    basins[i] = pg.Basin(**res)
                basins[i].ibasin = i + 1
                basins[i].id_basin = i + 1
                basins[i].id_downstream = connection[i + 1]
            self.basins = np.array(basins)
        elif isinstance(basins, np.ndarray):
            if basins.size == 0:
                raise ValueError("Empty numpy.ndarray not allowed!")
            for i, res in enumerate(basins):
                if isinstance(res, dict):
                    basins[i] = pg.Basin(**res)
                basins[i].ibasin = i + 1
                basins[i].id_basin = i + 1
                basins[i].id_downstream = connection[i + 1]
            self.basins = basins
        elif isinstance(basins, dict):
            if not basins.keys():
                raise ValueError("Empty dict not allowed!")
            values = []
            for i, (key, value) in enumerate(basins.items()):
                if isinstance(value, dict):
                    value = pg.Basin(**res)
                if key <= 0:
                    raise ValueError("Basin id needs to be greater than 0!")
                value.ibasin = i + 1
                value.id_basin = key
                value.id_downstream = connection[key]
                values.append(value)
            self.basins = np.array(values)
        else:
            raise ValueError("Input constructor not properly called!")
        
        self.nbasin = len(self.basins)
        self.set_nconfl()
        self.set_strahler_order()
        self.set_ngw_reservoir()
        self.set_meteo()

