"""
River parameters.
"""
from __future__ import annotations
from pygardenia.wrapper import CRiver

from pygardenia.core.parameter import Parameter
from pygardenia.core._abstract_wrapper import AbstractWrapper
from pygardenia.core._utils import _build_type, wrap_property

from pygardenia._typing import ParameterType

class RiverParameters(AbstractWrapper):
    """
    Parameters for calculating and/or optimizing river flow in m3/s.
    
    Parameters
    ----------
    area : dict or :class:`pygardenia.core.Parameter`, optional
        Watershed area (km²). This parameter can be optimized by regression by
        specifying opti=True. In this case, the eventual multiplicative
        correction factor defined in ... is not applied.
    minimum_riverflow : dict or :class:`pygardenia.core.Parameter`, optional
        Minimum flow rate imposed in the river (m3/s). This parameter can be
        optimized by regression by specifying opti=True.
    concentration_time : dict or :py:class:`pygardenia.core.Parameter`, optional
        Watershed concentration time (time step).
    propagation_time : dict or :py:class:`pygardenia.core.Parameter`, optional
        Watershed propagation time (time step). This is the time required for the
        sum of flows from upstream catchments to reach the outlet of the current
        catchment.
    weight : float, optional
        Weight given to river flow of the current catchment in the objective
        function when estimating model parameters. A zero value means no
        optimization of river flow for the current catchment.
    obslim : list, optional
        A list of two float values corresponding to the minimum and maximum
        limits of observed river flow values to take into account for 
        model parameter estimation.

    Returns
    -------
    :class:`pygardenia.core.RiverParameters`
    """

    _computed_attributes = (
        "area", "minimum_riverflow", "concentration_time",
        "propagation_time", "weight", "obslim"
    )
    _c_class = CRiver

    def __init__(
        self,
        area: ParameterType = None,
        minimum_riverflow: ParameterType = None,
        concentration_time: ParameterType = None,
        propagation_time: ParameterType = None,
        weight: float = 1.0,
        obslim: list = [0.0, 0.0]
    ) -> None: 
        self._init_c()

        if area is not None:
            self.area = _build_type(area, Parameter)
        if minimum_riverflow is not None:
            self.minimum_riverflow = _build_type(minimum_riverflow, Parameter)
        if concentration_time is not None:
            self.concentration_time = _build_type(concentration_time, Parameter)
        if propagation_time is not None:
            self.propagation_time = _build_type(propagation_time, Parameter)
        
        self.obslim = obslim
        self.weight = float(weight)
    
    @property
    @wrap_property(Parameter)
    def area(self) -> Parameter:
        return self._m.getArea()

    @area.setter
    def area(self, v: Parameter) -> None:
        self._m.setArea(v._m)

    @property
    @wrap_property(Parameter)
    def concentration_time(self) -> Parameter:
        return self._m.getConcentrationTime()

    @concentration_time.setter
    def concentration_time(self, v: Parameter) -> None:
        self._m.setConcentrationTime(v._m)

    @property
    @wrap_property(Parameter)
    def minimum_riverflow(self) -> Parameter:
        return self._m.getMinimumRiverflow()

    @minimum_riverflow.setter
    def minimum_riverflow(self, v: Parameter) -> None:
        self._m.setMinimumRiverflow(v._m)

    @property
    @wrap_property(Parameter)
    def propagation_time(self) -> Parameter:
        return self._m.getPropagationTime()

    @propagation_time.setter
    def propagation_time(self, v: Parameter) -> None:
        self._m.setPropagationTime(v._m)

    @property
    def weight(self) -> float:
        return self._m.getWeight()

    @weight.setter
    def weight(self, v: float) -> None:
        self._m.setWeight(v)

    @property
    def obslim(self) -> list:
        return self._m.getObslim()

    @obslim.setter
    def obslim(self, v: list) -> None:
        self._m.setObslim(v)