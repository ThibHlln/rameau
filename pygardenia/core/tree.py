"""
Watershed connection tree.
"""
from __future__ import annotations
from typing import Union, Optional, Dict, List

import numpy as np

from pygardenia.wrapper import CTree

from pygardenia.core import Watershed
from pygardenia.core._abstract_wrapper import AbstractWrapper
from pygardenia.core._utils import wrap_property

WatershedType = Union[
    List[Union[dict, Watershed]], Dict[int, Union[Watershed, dict]]
]

class Tree(AbstractWrapper):
    """Watershed connection tree.

    Parameters
    ----------
    watersheds : `list` or `dict`
        If provided as list, identifiers of each `Watershed`are deduced from
        their positions in the list, starting from 1. If provided as dictionary,
        keys correspond to user-defined identifiers. Identifiers needs to be
        consistent with the ones provided for the ``connection`` keyword.

    connection : `dict`, optional
        Dictionary of key/value integer pairs representing a watershed
        identifier starting from 1. Dictionary elements describe the connection
        between upstream watersheds and downstream watersheds. A 0 downstream
        value means that the corresponding upstream watershed is the watershed
        outlet.
    
    Returns
    -------
    `Tree`
        
    Examples
    --------
    Creation of three watersheds with default dummy parameters:

    >>> b1 = pg.Watershed()
    >>> b2 = pg.Watershed()
    >>> b3 = pg.Watershed()

    Creation of a watershed connection tree. Here b1 is connected to b3, b2 to
    b3, and b3 is the watershed outlet.

    >>> t = pg.Tree(watersheds=[b1, b2, b3], connection={1:3, 2:3, 3:0})
    >>> for w in t.watersheds:
    ...     print(f"Watershed {w.id}: {w.strahler_order}")
    Watershed 1: 1
    Watershed 2: 1
    Watershed 3: 2

    The ``watersheds`` keyword argument can be a dictionary with user-defined
    identifiers.

    >>> t = pg.Tree(
    ...     watersheds={9: b1, 1: b2, 2: b3}, connection={9:2, 1:2, 2:0}
    ... )
    >>> for w in t.watersheds:
    ...     print(f"Watershed {w.id}: {w.strahler_order}")
    Watershed 1: 1
    Watershed 2: 2
    Watershed 9: 1
    """

    _computed_attributes =  "watersheds", "connection"  # Order matters
    _c_class = CTree

    def __init__(
        self,
        watersheds: WatershedType,
        connection: Optional[Dict[int, int]] = None
    ) -> None: 
        self._init_c()

        if len(watersheds) == 1 and connection is None:
            connection = {1:0}
        elif len(watersheds) > 1 and connection is None:
            raise ValueError("Missing connection keyword argument")

        self.watersheds = watersheds
        self.connection = connection
    
    @staticmethod
    def from_csv(
        path: str,
        watersheds: WatershedType
    ) -> Tree:
        """
        Import connections between upstream and downstream watersheds from a csv
        file. The csv file must contain two columns of integer values, with a
        header line at the beginning of the file.
        
        Parameters
        ----------
        path : str
            File path to csv file.
        watersheds : list or dict
            list of `Watershed` for this watershed connection tree. Ids of each
            watershed are deduced from their positions in the list, starting
            from 1. If provided as dictionary, keys correspond to the ids of the
            watersheds and values either to `Watershed` object or dict. Keys
            needs to be consistent with the ``connection`` keyword.
        
        Returns
        -------
        `Tree`

        Examples
        --------
        The content of an example of connection tree csv file for three
        watersheds is shown below::

            Watershed Downstream
            1 3
            2 3
            3 0
        
        Assuming this content is written in the :file:`data/connection.csv` file,
        building a tree is done with:

        >>> wds = [pg.Watershed() for i in range(3)]
        >>> t = pg.Tree.from_csv(path="data/connection.csv", watersheds=wds)
        >>> for w in t.watersheds:
        ...     print(f"Watershed {w.id}: {w.strahler_order}")
        Watershed 1: 1
        Watershed 2: 1
        Watershed 3: 2
        """
        data = np.loadtxt(path, skiprows=1, dtype=int)
        connection = {row[0]:row[1] for row in data}
        return Tree(watersheds=watersheds, connection=connection)
    
    def to_csv(self, path: str) -> None:
        """
        Export a watershed connection dictionary to a csv file. 

        Parameters
        ----------
        path : str
            File path of csv file to export.
        """
        header = "Watershed Downstream\n"
        with open(path, 'w') as f:
            f.write(header)
            data = np.array(
                [[key, value] for key, value in self.connection.items()]
            )
            np.savetxt(f, data, fmt='%d')
    
    @property
    def connection(self) -> dict:
        """
        Dictionary of key/value integer pairs representing a watershed
        identifier starting from 1.

        Returns
        -------
        `dict`
        """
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
    def watersheds(self) -> list[Watershed]:
        """
        List of `Watershed`. If this attribute is set directly
        without passing by the `Tree` constructor, connection 
        is reseted and all watersheds considered as disconnected. You needs to
        set again the `connection` attribute.

        Returns
        -------
        `list`
        """
        return [self._ctopy_bas(bas) for bas in self._m.getWatersheds()]

    @wrap_property(Watershed)
    def _ctopy_bas(self, __watershed):
        return __watershed
    
    @watersheds.setter
    def watersheds(self, watersheds: WatershedType) -> None:
        if isinstance(watersheds, list):
            if not bool(watersheds):
                raise ValueError("Empty list not allowed")
        elif isinstance(watersheds, dict):
            if not watersheds.keys():
                raise ValueError("Empty dict not allowed")
            keys = list(watersheds.keys())
            keys.sort()
            watersheds = [watersheds[key] for key in watersheds.keys()]
        else:
            raise TypeError(f"{type(watersheds)} type not allowed.")
        watersheds2 = [
            Watershed(**b) if isinstance(b, dict) else b for b in watersheds
        ]
        self._m.setWatersheds([b._m for b in watersheds2])
    