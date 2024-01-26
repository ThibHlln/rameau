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
    Meteorological parameters to calculate meteorological time series of a given
    watershed from the inputs
    
    Parameters
    ----------
    columns : list or numpy.ndarray
        Column numbers of input files used to calculate meteorological time
        series. Index of column numbers starts from 1.

    weights : list or numpy.ndarray
        Weights to be applied to each meteorlogical time series corresponding to
        the column numbers in the columns keyword argument.

    Notes
    -----

    The meteorological time series (rainfall, potential evapotranspiration,
    snowfall or temperature) provided for a given watershed are derived from the
    weighted average of the whole meteorological time series defined in a
    pygardenia model.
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
        
        if len(columns) != len(weights):
            raise ValueError("Inconsistent sizes between weights and column.")
        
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