"""
States collection.
"""

from __future__ import annotations
from typing import Union

from pygardenia.wrapper import CStatesCollection

from pygardenia.core.states import States
from pygardenia.core._abstract_wrapper import AbstractWrapper

from pygardenia.core._utils import wrap_property

class StatesCollection(AbstractWrapper):
    """
    States collection.
    
    Parameters
    ----------
    states : list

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
        self.states = states

    @staticmethod
    def from_file(path: str) -> StatesCollection:
        """
        Load `StatesCollection` from text file.

        Parameters
        ----------

        path: str
            Text file.
        """
        sc = StatesCollection.__new__(StatesCollection)
        sc._m = CStatesCollection()
        err = sc._m.from_file(path)
        if err.getStat() != 0:
            raise RuntimeError(err.getMessage())
        return sc
    
    @property
    def states(self) -> list[States]:
        return [self._ctopy_sta(sta) for sta in self._m.getStates()]

    @wrap_property(States)
    def _ctopy_sta(self, __states):
        return __states
    
    @states.setter
    def states(self, v: list) -> None:
        self._m.setStates([vv._m for vv in v])