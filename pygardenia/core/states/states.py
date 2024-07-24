"""
Model states.
"""

from __future__ import annotations
from pygardenia.wrapper import CStates

from pygardenia.core._abstract_wrapper import AbstractWrapper

class States(AbstractWrapper):
    """
    Model states.

    Parameters
    ----------
    h_thornthwaite: float, optional
    h_progressive: float, optional
    h_transfer: float, optional
    h_snow: float, optional
    r_snow: float, optional
    h_groundwater: list, optional
    """

    _computed_attributes = (
        "h_thornthwaite", "h_progressive", "h_transfer",
        "h_snow", "r_snow", "h_groundwater", "q_local",
        "q_outlet"
    )
    _c_class = CStates

    def __init__(
            self,
            h_thornthwaite: float = 0.0,
            h_progressive: float = 0.0,
            h_transfer: float = 0.0,
            h_snow: float = 0.0,
            r_snow: float = 0.0,
            h_groundwater: list[float] = [0.0],
            q_local: list[float] = [0.0, 0.0],
            q_outlet: list[float] = [0.0, 0.0]
        ) -> None: 
        self._init_c()

        self.h_thornthwaite = h_thornthwaite
        self.h_progressive = h_progressive
        self.h_transfer = h_transfer
        self.h_snow = h_snow
        self.r_snow = r_snow
        self.h_groundwater = h_groundwater
        self.q_local = q_local
        self.q_outlet = q_outlet
    
    @property
    def h_thornthwaite(self) -> float:
        return self._m.getHThornthwaite()

    @h_thornthwaite.setter
    def h_thornthwaite(self, v: float) -> None:
        self._m.setHThornthwaite(v)

    @property
    def h_progressive(self) -> float:
        return self._m.getHProgressive()

    @h_progressive.setter
    def h_progressive(self, v: float) -> None:
        self._m.setHProgressive(v)

    @property
    def h_transfer(self) -> float:
        return self._m.getHTransfer()

    @h_transfer.setter
    def h_transfer(self, v: float) -> None:
        self._m.setHTransfer(v)

    @property
    def h_snow(self) -> float:
        return self._m.getHSnow()

    @h_snow.setter
    def h_snow(self, v: float) -> None:
        self._m.setHSnow(v)

    @property
    def r_snow(self) -> float:
        return self._m.getRSnow()

    @r_snow.setter
    def r_snow(self, v: float) -> None:
        self._m.setRSnow(v)
    
    @property
    def h_groundwater(self) -> list[float]:
        return self._m.getArray(0)

    @h_groundwater.setter
    def h_groundwater(self, v: list[float]) -> None:
        if v:
            self._m.setArray(v, 0)

    @property
    def q_local(self) -> list[float]:
        return self._m.getArray(1)

    @q_local.setter
    def q_local(self, v: list[float]) -> None:
        if v:
            if len(v) < 2:
                v = [0 for i in range(2 - len(v))] + v
            self._m.setArray(v, 1)

    @property
    def q_outlet(self) -> list[float]:
        return self._m.getArray(2)

    @q_outlet.setter
    def q_outlet(self, v: list[float]) -> None:
        if v:
            if len(v) < 2:
                v = [0 for i in range(2 - len(v))] + v
            self._m.setArray(v, 2)