"""
Optimization settings.
"""

from __future__ import annotations
from typing import Optional
import datetime

from pygardenia.wrapper import COptimizationSettings

from pygardenia.core._abstract_wrapper import AbstractWrapper
from pygardenia.core._utils import _check_literal, _set_datetime, _get_datetime
from pygardenia._typing import MethodType, TransformationType, ObjFunctionType

class OptimizationSettings(AbstractWrapper):
    """
    Optimization settings.
    
    Parameters
    ----------
    starting_date: datetime.datetime, optional
    ending_date: datetime.datetime, optional
    transformation: str, optional
    method: str, optional
    river_objective_function: str, optional
    maxit: int, optional
    selected_watersheds: list, optional
    """

    _computed_attributes = (
        "maxit", "starting_date",
        "ending_date", "method", "transformation",
        "river_objective_function", "selected_watersheds",
        "verbose"
    )
    _c_class = COptimizationSettings

    def __init__(
        self,
        maxit: int = 0,
        starting_date: datetime.datetime = None,
        ending_date: datetime.datetime = None,
        method: MethodType = "all",
        transformation: TransformationType = "no",
        river_objective_function: ObjFunctionType = 'nse',
        selected_watersheds: Optional[list[int]] = None,
        verbose: bool = False
    ) -> None: 
        self._init_c()

        self.maxit = maxit

        if starting_date is not None:
            self.starting_date = starting_date
        else:
            self.starting_date = datetime.datetime(9999, 12, 31)

        if ending_date is not None:
            self.ending_date = ending_date
        else:
            self.ending_date = datetime.datetime(9999, 12, 31)

        _check_literal(
            transformation, ["no", "square root", "inverse", "fifth root", "log"]
        )
        self.transformation = transformation

        _check_literal(
            method, ["all", "strahler", "independent"]
        )
        self.method = method

        _check_literal(
            river_objective_function, ["nse", "kge", "kge_2012"]
        )
        self.river_objective_function = river_objective_function

        if selected_watersheds is not None:
            if isinstance(selected_watersheds, list):
                self.selected_watersheds = selected_watersheds
            else:
                raise TypeError(f"Type {type(selected_watersheds)} not allowed.")
        
        self.verbose = verbose

    @property
    @_get_datetime
    def starting_date(self) -> datetime.datetime:
        return self._m.getStartingDate()

    @starting_date.setter
    @_set_datetime
    def starting_date(self, v: datetime.datetime) -> None:
        self._m.setStartingDate(v)

    @property
    @_get_datetime
    def ending_date(self) -> datetime.datetime:
        return self._m.getEndingDate()

    @ending_date.setter
    @_set_datetime
    def ending_date(self, v: datetime.datetime) -> None:
        self._m.setEndingDate(v)

    @property
    def method(self) -> str:
        return self._m.getMethod()

    @method.setter
    def method(self, v: str) -> None:
        self._m.setMethod(v)

    @property
    def transformation(self) -> str:
        return self._m.getTransformation()

    @transformation.setter
    def transformation(self, v: str) -> None:
        self._m.setTransformation(v)

    @property
    def river_objective_function(self) -> str:
        return self._m.getObjectiveFunction()

    @river_objective_function.setter
    def river_objective_function(self, v: str) -> None:
        self._m.setObjectiveFunction(v)

    @property
    def selected_watersheds(self) -> list[int]:
        return self._m.getSelectedWatersheds()

    @selected_watersheds.setter
    def selected_watersheds(self, v) -> None:
        if v:
            self._m.setSelectedWatersheds(v)

    @property
    def maxit(self) -> int:
        return self._m.getMaxit()

    @maxit.setter
    def maxit(self, v: int) -> None:
        self._m.setMaxit(v)

    @property
    def verbose(self) -> bool:
        return self._m.getVerbose()

    @verbose.setter
    def verbose(self, v: bool) -> None:
        self._m.setVerbose(v)
