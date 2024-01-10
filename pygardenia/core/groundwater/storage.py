"""This module contains the StorageParameters class in Pygardenia.

.. codeauthor:: J.P. Vergnes, BRGM French Geological Survey.
"""

from pygardenia.wrapper import CStorage

from pygardenia.core.parameter import Parameter
from pygardenia.core._abstract_wrapper import AbstractWrapper

from pygardenia._typing import ParameterType
from pygardenia.core._utils import _build_type, wrap_property

class StorageParameters(AbstractWrapper):
    """Class that initiates storage parameters in pygardenia.
    
    Parameters
    ----------
    coefficient: dict or :py:class:`pygardenia.core.Parameter`, optional
    regression: bool, optional
    """

    _computed_attributes = ("coefficient", "regression")
    _c_class = CStorage

    def __init__(
            self,
            coefficient: ParameterType = None,
            regression=False
        ) -> None: 
        self._init_c()

        if coefficient is not None:
            self.coefficient = _build_type(coefficient, Parameter)
        
        self.regression = regression
    
    @property
    @wrap_property(Parameter)
    def coefficient(self) -> Parameter:
        return self._m.getCoefficient()

    @coefficient.setter
    def coefficient(self, v: Parameter) -> None:
        self._m.setCoefficient(v._m)

    @property
    def regression(self) -> bool:
        return self._m.getRegression()

    @regression.setter
    def regression(self, v: bool) -> None:
        self._m.setRegression(v)