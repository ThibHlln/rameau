"""This module contains the Tree class in Pygardenia.

.. codeauthor:: J.P. Vergnes, BRGM French Geological Survey.
"""

from typing import Union, Optional
import numpy as np

from pygardenia.wrapper import CTree

from pygardenia.core import Basin
from pygardenia.core._abstract_wrapper import AbstractWrapper

from pygardenia.core._utils import wrap_property

BasinType = Union[list[Union[dict, Basin]], dict[int, Union[Basin, dict]]]

class Tree(AbstractWrapper):
    """Class that initiates a basin tree in pygardenia.
    
    Parameters
    ----------
    basins: list or dict
    connection: dict, optional
    """

    _computed_attributes = "basins", "connection"  # Order matters
    _c_class = CTree

    def __init__(
        self,
        basins: BasinType,
        connection: Optional[dict[int, int]] = None
    ) -> None: 
        self._init_c()

        if len(basins) == 1 and connection is None:
            connection = {1:0}
        elif len(basins) > 1 and connection is None:
            raise ValueError("connection keyword required.")

        self.basins = basins
        self.connection = connection
    
    @staticmethod
    def from_csv(
        path: str,
        basins: BasinType
    ) -> None:
        """
        """
        data = np.loadtxt(path, skiprows=1, dtype=int)
        connection = {row[0]:row[1] for row in data}
        return Tree(basins=basins, connection=connection)
    
    def to_csv(self, path: str) -> None:
        """
        """
        header = "Basin Downstream\n"
        with open(path, 'w') as f:
            f.write(header)
            data = np.array([[key, value] for key, value in self.connection.items()])
            np.savetxt(f, data, fmt='%d')
    
    @property
    def connection(self) -> dict:
        data = self._m.getConnection()
        return {row[1]:row[2] for row in data.T}
    
    @connection.setter
    def connection(self, v: dict) -> None:
        ids = np.empty((3, len(v)))
        keys = list(v.keys())
        keys.sort()
        for i, key in enumerate(keys):
            ids[0, i] = i + 1
            ids[1, i] = key
            ids[2, i] = v[key]
        ids = np.asfortranarray(ids)
        self._m.setConnection(ids)

    @property
    def basins(self) -> list[Basin]:
        return [self._ctopy_bas(bas) for bas in self._m.getBasins()]

    @wrap_property(Basin)
    def _ctopy_bas(self, __basin):
        return __basin
    
    @basins.setter
    def basins(self, basins) -> None:
        if isinstance(basins, list):
            if not bool(basins):
                raise ValueError("Empty list not allowed!")
        elif isinstance(basins, dict):
            if not basins.keys():
                raise ValueError("Empty dict not allowed!")
            keys = list(basins.keys())
            keys.sort()
            basins = [basins[key] for key in basins.keys()]
        else:
            raise TypeError(f"Type {type(basins)} not allowed.")
        basins2 = [Basin(**b) if isinstance(b, dict) else b for b in basins]
        self._m.setBasins([b._m for b in basins2])
    