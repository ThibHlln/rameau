"""
Transfer reservoir.
"""

from typing import Union, Optional

from pygardenia.wrapper import CTransferReservoir

from pygardenia.core.parameter import Parameter
from pygardenia.core import OverflowParameters
from pygardenia.core._abstract_wrapper import AbstractWrapper

from pygardenia._typing import ParameterType
from pygardenia.core._utils import _build_type, wrap_property

class TransferReservoir(AbstractWrapper):
    """
    Transfer reservoir.
    
    Parameters
    ----------
    halflife: dict or :py:class:`pygardenia.core.Parameter`, optional
    runsee: dict or :py:class:`pygardenia.core.Parameter`, optional
    overflow: dict or :py:class:`pygardenia.core.OverflowParameters`, optional


    Notes
    -----

    \[
        \frac{dH}{dt} = -q_r - q_s
    \]

   \left \{
   \begin{array}{r c l}
      q_r & = & -\frac{H^2}{Rt_{h}} \\
      q_s & = & \frac{H}{t_{h}} \\
   \end{array}
   \right
    

    Examples
    --------
    """

    _computed_attributes = "halflife", "runsee", "overflow"
    _c_class = CTransferReservoir

    def __init__(
        self,
        halflife: ParameterType = None,
        runsee: ParameterType = None,
        overflow: Optional[Union[dict, OverflowParameters]] = None,
    ) -> None: 
        self._init_c()

        if halflife is not None:
            self.halflife = _build_type(halflife, Parameter)
        if runsee is not None:
            self.runsee = _build_type(runsee, Parameter)
        if overflow is not None:
            self.overflow = _build_type(overflow, OverflowParameters)
    
    @property
    @wrap_property(Parameter)
    def halflife(self) -> Parameter:
        return self._m.getHalflife()

    @halflife.setter
    def halflife(self, v: Parameter) -> None:
        self._m.setHalflife(v._m)

    @property
    @wrap_property(Parameter)
    def runsee(self) -> Parameter:
        return self._m.getRunsee()

    @runsee.setter
    def runsee(self, v: Parameter) -> None:
        self._m.setRunsee(v._m)

    @property
    @wrap_property(OverflowParameters)
    def overflow(self) -> OverflowParameters:
        return self._m.getOverflow()

    @overflow.setter
    def overflow(self, v) -> None:
        self._m.setOverflow(v._m)