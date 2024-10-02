"""
States collection.
"""

from __future__ import annotations
from typing import Union

import numpy as np

from pygardenia.wrapper import CStatesCollection

from pygardenia.core.states import States
from pygardenia.core._abstract_wrapper import AbstractWrapper

from pygardenia.core._utils import wrap_property, _raise_type_error

class StatesCollection(AbstractWrapper):
    """
    States collection.
    
    Parameters
    ----------
    states : `list`
        List of watershed `States` to store in the `StatesCollection`.

    Return
    ------
    `StatesCollection`
    """

    _computed_attributes = "states",
    _c_class = CStatesCollection

    def __init__(
            self,
            states: list[Union[States, dict]],
        ) -> None: 
        self._init_c()

        if not bool(states):
            raise ValueError("Empty list not allowed!")
        for i, res in enumerate(states):
            if isinstance(res, dict):
                states[i] = States(**res)
            elif not isinstance(res, States):
                _raise_type_error(res)
        self.states = states

    @staticmethod
    def from_file(path: str) -> StatesCollection:
        """
        Load `StatesCollection` from the text file.

        Parameters
        ----------
        path: `str`
            Path to the text file to load.
        
        Returns
        -------
        `StatesCollection`
        """
        sc = StatesCollection.__new__(StatesCollection)
        sc._m = CStatesCollection()
        err = sc._m.from_file(path)
        if err.getStat() != 0:
            raise RuntimeError(err.getMessage())
        return sc
    
    def to_file(
            self,
            path: str,
            index: Union[list[int], np.ndarray[int]] = None
        ) -> None:
        """
        Dump `StatesCollection` to text file.

        Parameters
        ----------
        path: `str`
            Path to the text file.

        index: `list` or `ndarray`
            Integer indexes to associate with each `States` 
            watershed stored in the `StatesCollection`. If `None`,
            default to a range of integer from 1 to the number
            of stored `States`.
        """
        if index is None:
            index = list(range(1, len(self.states) + 1))
        else:
            a = len(index)
            b = len(self.states)
            if a != b:
                raise ValueError(
                    f"Length mismatch: passed index has {a} elements, StatesCollection has {b} elements"
                )
        self._m.to_file(path, index)
    
    @property
    def states(self) -> list[States]:
        """
        Stored `States` in the `StatesCollection`.

        Returns
        -------
        `list`
        """
        return [self._ctopy_sta(sta) for sta in self._m.getStates()]

    def _ctopy_sta(self, __states):
        b = States.__new__(States)
        b._m = __states
        return b
    
    @states.setter
    def states(self, v: list) -> None:
        self._m.setStates([vv._m for vv in v])