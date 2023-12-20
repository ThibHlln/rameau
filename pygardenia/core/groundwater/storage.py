"""This module contains the StorageParameters class in Pygardenia.

.. codeauthor:: J.P. Vergnes, BRGM French Geological Survey.
"""

from pygardenia.wrapper import CStorage

from pygardenia.core.parameter import Parameter
from pygardenia.core._abstract_wrapper import AbstractWrapper

from pygardenia._typing import (
    ParameterType,
)
from pygardenia._utils import _build_type, wrap_property

class StorageParameters(CStorage, AbstractWrapper):
    """Class that initiates storage parameters in pygardenia.
    
    Parameters
    ----------
    coefficient: dict or :py:class:`pygardenia.core.Parameter`, optional
    regression: bool, optional
    """

    _computed_attributes = ("coefficient", "regression")

    def __init__(
            self,
            coefficient: ParameterType = None,
            regression=False
        ) -> None: 
        super().__init__()

        self.coefficient: Parameter

        if coefficient is not None:
            self.coefficient = _build_type(coefficient, Parameter)
        
        self.regression = regression
    
    @property
    @wrap_property(Parameter)
    def coefficient(self):
        return self._getCoefficient()

    @coefficient.setter
    def coefficient(self, v):
        self._setCoefficient(v)
