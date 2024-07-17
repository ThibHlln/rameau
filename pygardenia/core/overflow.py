"""
Overflow parameters.
"""

from typing import Literal

from pygardenia.wrapper import COverflow

from pygardenia.core import Parameter
from pygardenia.core._abstract_wrapper import AbstractWrapper

from pygardenia._typing import ParameterType
from pygardenia.core._utils import _build_type, wrap_property, _check_literal

class OverflowParameters(AbstractWrapper):
    """Overflow parameters.
    
    Parameters
    ----------
    halflife : `dict` or `Parameter`, optional
        Half-life parameter (unit in number of time step).

    threshold : `dict` or `Parameter`, optional
        Overflow threshold (mm).

    loss : `str`, optional
        Fate of overflow (only for transfer reservoir).

            =================  =========================================
            loss               description
            =================  =========================================
            ``'no'``           Overflow is directly added to the river
                               flow.
            ``'loss'``         Overflow quit the system.

            ``'groundwater'``  Oveflow is added to the baseflow
                               component of the river flow.
            =================  =========================================
    
    Returns
    -------
    `OverflowParameters`
    """

    _computed_attributes = "halflife", "threshold", "loss"
    _c_class = COverflow

    def __init__(
        self,
        halflife: ParameterType = None,
        threshold: ParameterType = None,
        loss: Literal['no', 'groundwater', 'loss'] = 'no',
    ) -> None: 
        self._init_c()

        if halflife is not None:
            self.halflife = _build_type(halflife, Parameter)
        if threshold is not None:
            self.threshold = _build_type(threshold, Parameter)
        
        _check_literal(loss, ["no", "groundwater", "loss"])
        self.loss = loss
    
    @property
    @wrap_property(Parameter)
    def halflife(self) -> Parameter:
        """Half-life parameter (unit in number of time step).

        Returns
        -------
        `Parameter`
        """
        return self._m.getHalflife()

    @halflife.setter
    def halflife(self, v: Parameter) -> None:
        self._m.setHalflife(v._m)

    @property
    @wrap_property(Parameter)
    def threshold(self) -> Parameter:
        """Overflow hreshold (mm).

        Returns
        -------
        `Parameter`
        """
        return self._m.getThreshold()

    @threshold.setter
    def threshold(self, v: Parameter) -> None:
        self._m.setThreshold(v._m)

    @property
    def loss(self) -> str:
        """Fate of overflow (only for transfer reservoir).

        Returns
        -------
        `str`
        """
        return self._m.getLoss()

    @loss.setter
    def loss(self, v: str) -> None:
        self._m.setLoss(v)