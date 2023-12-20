"""This module contains the GroundwaterParameters class in Pygardenia.

.. codeauthor:: J.P. Vergnes, BRGM French Geological Survey.
"""

import numpy as np
from typing import Union, Optional

from pygardenia.wrapper import CGroundwater

from pygardenia.core.parameter import Parameter
from pygardenia.core.groundwater import StorageParameters, GroundwaterReservoir
from pygardenia.core._abstract_wrapper import AbstractWrapper

from pygardenia._typing import (
    ParameterType,
)
from pygardenia._utils import _build_type, wrap_property

class GroundwaterParameters(CGroundwater, AbstractWrapper):
    """Class that initiates a groundwater parameters in pygardenia.
    
    Parameters
    ----------
    reservoirs: list
    storage: dict or :py:class:`pygardenia.core.groundwater.StorageParameters`, optional
    base_level: dict or :py:class:`pygardenia.core.Parameter`, optional
    weight: float, optional
    obslim: list, optional
    observed_reservoir: int, optional
    """

    _computed_attributes = (
        "storage", "base_level", "weight", "obslim",
        "observed_reservoir", "reservoirs"
    )

    def __init__(
            self,
            reservoirs: list[GroundwaterReservoir],
            storage:  Optional[Union[dict, StorageParameters]]= None,
            base_level: ParameterType = None,
            weight: float = 0.0,
            obslim: list = [0.0, 0.0],
            observed_reservoir: int = 1,
        ) -> None: 
        super().__init__()

        self.storage: StorageParameters
        self.base_level: Parameter
        self.obslim: list

        if storage is not None:
            self.storage = _build_type(storage, StorageParameters)
        if base_level is not None:
            self.base_level = _build_type(base_level, Parameter)
        
        self.weight = float(weight)
        self.obslim = obslim
        self.observed_reservoir = int(observed_reservoir)

        tmp = []
        if isinstance(reservoirs, list):
            if not bool(reservoirs):
                raise ValueError("Empty list not allowed!")
            for res in reservoirs:
                if isinstance(res, dict):
                    tmp.append(GroundwaterReservoir(**res))
                else:
                    tmp.append(res)
        elif isinstance(reservoirs, np.ndarray):
            if reservoirs.size == 0:
                raise ValueError("Empty numpy.ndarray not allowed!")
            for res in reservoirs:
                if isinstance(res, dict):
                    tmp.append(GroundwaterReservoir(**res))
                else:
                    tmp.append(res)
        else:
            raise TypeError(f"Type {type(reservoirs)} not allowed.")
        self.reservoirs = tmp
    
    @property
    @wrap_property(StorageParameters)
    def storage(self):
        return self._getStorage()

    @storage.setter
    def storage(self, v):
        self._setStorage(v)

    @property
    @wrap_property(Parameter)
    def base_level(self):
        return self._getBaseLevel()

    @base_level.setter
    def base_level(self, v):
        self._setBaseLevel(v)
    
    @property
    def reservoirs(self):
        m = []
        for __reservoir in self._getReservoirs():
            m.append(self._reservoir(__reservoir))
        return m
    
    @reservoirs.setter
    def reservoirs(self, v):
        self._setReservoirs(v)
    
    def _reservoir(self, __reservoir):
        return GroundwaterReservoir(
            **{key:getattr(__reservoir, key) 
               for key in GroundwaterReservoir._computed_attributes}
        )
