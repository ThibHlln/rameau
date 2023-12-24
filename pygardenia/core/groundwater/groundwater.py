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
from pygardenia.core._utils import _build_type, wrap_property

class GroundwaterParameters(AbstractWrapper):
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
            reservoirs: list[GroundwaterReservoir] = [GroundwaterReservoir()],
            storage:  Optional[Union[dict, StorageParameters]]= None,
            base_level: ParameterType = None,
            weight: float = 0.0,
            obslim: list = [0.0, 0.0],
            observed_reservoir: int = 1,
        ) -> None: 
        self._m = CGroundwater()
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
                raise ValueError("Empty list not allowed.")
        elif isinstance(reservoirs, np.ndarray):
            if reservoirs.size == 0:
                raise ValueError("Empty numpy.ndarray not allowed.")
        else:
            raise TypeError(f"Type {type(reservoirs)} not allowed.")

        for res in reservoirs:
            if isinstance(res, dict):
                tmp.append(GroundwaterReservoir(**res))
            else:
                tmp.append(res)

        self.reservoirs = tmp
    
    @property
    @wrap_property(StorageParameters)
    def storage(self):
        return self._m.storage

    @storage.setter
    def storage(self, v: StorageParameters):
        self._m.storage = v._m

    @property
    @wrap_property(Parameter)
    def base_level(self):
        return self._m.base_level

    @base_level.setter
    def base_level(self, v: Parameter):
        self._m.base_level = v._m
    
    @property
    def reservoirs(self):
        return [self._ctopy_res(res) for res in self._m.reservoirs]

    @wrap_property(GroundwaterReservoir)
    def _ctopy_res(self, __reservoir):
        return __reservoir
    
    @reservoirs.setter
    def reservoirs(self, v: list):
        self._m.reservoirs = [vv._m for vv in v]

    @property
    def weight(self):
        return self._m.weight

    @weight.setter
    def weight(self, v: float):
        self._m.weight = v

    @property
    def observed_reservoir(self):
        return self._m.observed_reservoir

    @observed_reservoir.setter
    def observed_reservoir(self, v: int):
        self._m.observed_reservoir = v

    @property
    def obslim(self):
        return self._m.obslim

    @obslim.setter
    def obslim(self, v: list):
        self._m.obslim = v