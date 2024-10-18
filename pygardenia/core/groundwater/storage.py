"""
Storage parameters.
"""

from pygardenia.wrapper import CStorage

from pygardenia.core.parameter import Parameter
from pygardenia.core._abstract_wrapper import AbstractWrapper

from pygardenia._typing import ParameterType
from pygardenia.core._utils import _build_parameter, wrap_property

class StorageParameters(AbstractWrapper):
    """Storage parameters
    
    Parameters
    ----------
    coefficient : `dict` or `Parameter`, optional
        Storage coefficient (%).

    regression: bool, optional
        If True, storage coefficient will be optimized by regression. If False
        it will be optimized by bounded optimization method.
    
    Returns
    -------
    `StorageParameters`
    """
    _computed_attributes = "coefficient", "regression"
    _c_class = CStorage

    def __init__(
            self,
            coefficient: ParameterType = None,
            regression=False
        ) -> None: 
        self._init_c()

        if coefficient is not None:
            self.coefficient = _build_parameter(coefficient)
        
        self.regression = regression
    
    @property
    @wrap_property(Parameter)
    def coefficient(self) -> Parameter:
        """_summary_

        Returns
        -------
            _description_
        """
        return self._m.getCoefficient()

    @coefficient.setter
    def coefficient(self, v: Parameter) -> None:
        self._m.setCoefficient(v._m)

    @property
    def regression(self) -> bool:
        """_summary_

        Returns
        -------
            _description_
        """
        return self._m.getRegression()

    @regression.setter
    def regression(self, v: bool) -> None:
        self._m.setRegression(v)