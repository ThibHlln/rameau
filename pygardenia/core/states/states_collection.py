"""This module contains the StatesCollection class in Pygardenia.

.. codeauthor:: J.P. Vergnes, BRGM French Geological Survey.
"""

import numpy as np
from typing import Union

from pygardenia.wrapper import CStatesCollection

from pygardenia.core.states import States
from pygardenia.core._abstract_wrapper import AbstractWrapper

from pygardenia.core._utils import wrap_property

class StatesCollection(AbstractWrapper):
    """Class that initiates a states collection in pygardenia.
    
    Parameters
    ----------
    states: list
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
    
    
    @property
    def states(self):
        return [self._ctopy_sta(sta) for sta in self._m.getStates()]

    @wrap_property(States)
    def _ctopy_sta(self, __states):
        return __states
    
    @states.setter
    def states(self, v: list):
        self._m.setStates([vv._m for vv in v])