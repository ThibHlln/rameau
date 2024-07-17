"""
Collection of meteorological parameters.
"""

from __future__ import annotations
from typing import Union
import numpy as np

from pygardenia.wrapper import CMeteo

from pygardenia.core._abstract_wrapper import AbstractWrapper

class Meteo(AbstractWrapper):
    """ Collection of meteorological parameters to calculate meteorological time
    series of a given watershed from given inputs.
    
    Parameters
    ----------
    columns : list or numpy.ndarray
        Column numbers of input files used to calculate meteorological time
        series. Index of column numbers starts from 1.

    weights : list or numpy.ndarray
        Weights to be applied to each meteorological time series corresponding
        to the column numbers of the ``columns`` keyword argument.
    
    Returns
    -------
    `Meteo`

    Notes
    -----
    The meteorological time series (rainfall, |PET|, snowfall or temperature)
    provided for a given watershed are derived from the weighted average of the
    meteorological time series assigned to the ``columns`` keyword values using
    the ``weights`` keyword values for averaging.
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
        """Column numbers of input files used to calculate meteorological time
        series. Index of column numbers starts from 1.

        Returns
        -------
        `list`
        """
        return self._m.getColumns()

    @columns.setter
    def columns(self, v: list) -> None:
        self._m.setColumns(v)

    @property
    def weights(self) -> list:
        """Weights to be applied to each meteorological time series
        corresponding to the column numbers of the ``columns`` keyword argument.

        Returns
        -------
        `list`
        """
        return self._m.getWeights()

    @weights.setter
    def weights(self, v: list) -> None:
        self._m.setWeights(v)