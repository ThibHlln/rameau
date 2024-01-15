"""
Meteo parameters.
"""

from __future__ import annotations
from typing import Union
import numpy as np

from pygardenia.wrapper import CMeteo

from pygardenia.core._abstract_wrapper import AbstractWrapper

class Meteo(AbstractWrapper):
    """
    Meteo parameters.
    
    Parameters
    ----------
    columns: list or numpy.ndarray, optional
    weights: list or numpy.ndarray, optional
    """

    _computed_attributes = "columns", "weights"
    _c_class = CMeteo

    def __init__(
            self,
            columns: Union[list[int],  np.ndarray[int]] ,
            weights: Union[list[float], np.ndarray[float]]
        ) -> None: 
        self._init_c()

        if isinstance(columns, list):
            self.columns = columns
        elif isinstance(columns, np.ndarray):
            self.columns = columns.tolist()
        else:
            raise TypeError(f"Type {type(columns)} not allowed.")

        if isinstance(weights, list):
            self.weights = weights
        elif isinstance(weights, np.ndarray):
            self.weights = weights.tolist()
        else:
            raise TypeError(f"Type {type(weights)} not allowed.")
        
    @property
    def columns(self) -> list:
        return self._m.getColumns()

    @columns.setter
    def columns(self, v: list) -> None:
        self._m.setColumns(v)

    @property
    def weights(self) -> list:
        return self._m.getWeights()

    @weights.setter
    def weights(self, v: list) -> None:
        self._m.setWeights(v)