"""This module contains the Model class in Pygardenia.

.. codeauthor:: J.P. Vergnes, BRGM French Geological Survey.
"""
from __future__ import annotations

from typing import Union, Optional, Literal
import datetime
import pandas as pd
import numpy as np

from pygardenia.wrapper import CModel
from pygardenia.core.settings import (
    SimulationSettings, ForecastSettings, OptimizationSettings
)
from pygardenia.core.inputs import InputCollection
from pygardenia.core.states import StatesCollection, States
from pygardenia.core import Tree, Simulation, OptiSimulation, ForecastSimulation
from pygardenia.core._utils import _check_literal
from pygardenia._typing import MethodType, TransformationType, ObjFunctionType

from pygardenia.core._abstract_wrapper import AbstractWrapper
from pygardenia.core._utils import _build_type, wrap_property

class Model(AbstractWrapper):
    """Class that initiates a Pygardenia parameter.
    
    Parameters
    ----------
    tree: dict or :py:class:`pygardenia.core.Tree`.
    inputs: dict or :py:class:`pygardenia.core.inputs.InputCollection`.
    init_states: dict or :py:class:`pygardenia.core.inputs.StatesCollection`, optionnal.
    simulation_settings: dict or :py:class:`pygardenia.core.settings.SimulationSettings`, optionnal.
    optimization_settings: dict or :py:class:`pygardenia.core.settings.OptimizationSettings`, optionnal.
    forecast_settings: dict or :py:class:`pygardenia.core.settings.ForecastSettings`, optionnal.
    """

    _computed_attributes = (
        "tree", "inputs", "init_states", "simulation_settings",
        "optimization_settings", "forecast_settings"
    )
    _c_class = CModel

    def __init__(
        self,
        tree: Union[dict, Tree],
        inputs: Union[dict, InputCollection],
        init_states: Optional[
            Union[list[Union[dict, States]], Union[dict, StatesCollection]]
        ] = None,
        simulation_settings: Optional[Union[dict, SimulationSettings]] = None,
        optimization_settings: Optional[Union[dict, OptimizationSettings]] = None,
        forecast_settings: Optional[Union[dict, ForecastSettings]] = None
    ) -> None: 
        self._init_c()

        self.tree = _build_type(tree, Tree)
        self.inputs = _build_type(inputs, InputCollection)
        if init_states is not None:
            if isinstance(init_states, (list)):
                self.init_states = StatesCollection(states=init_states)
            else:
                self.init_states = _build_type(init_states, StatesCollection)
        else:
            self._m.set_default_init_states()

        if simulation_settings is not None:
            self.simulation_settings = _build_type(
                simulation_settings, SimulationSettings
            )
        else:
            self.simulation_settings = SimulationSettings()

        if optimization_settings is not None:
            self.optimization_settings = _build_type(
                optimization_settings, OptimizationSettings
            )
        else:
            self.optimization_settings = OptimizationSettings()

        if forecast_settings is not None:
            self.forecast_settings = _build_type(
                forecast_settings, ForecastSettings
            )
        else:
            self.forecast_settings = ForecastSettings()
    
    @wrap_property(Simulation)
    def run_simulation(self) -> Simulation:
        """
        Run a simulation.
        """
        sim, err = self._m.run_simulation()
        if err.getStat() != 0:
            raise RuntimeError(err.getMessage())
        return sim

    @wrap_property(OptiSimulation)
    def run_optimization(
        self,
        maxit: Optional[int] = None,
        starting_date: Optional[datetime.datetime] = None,
        ending_date: Optional[datetime.datetime] = None,
        method: MethodType = "all",
        transformation: TransformationType = "no",
        river_objective_function: ObjFunctionType = 'nse',
        selected_basins: Optional[list[int]] = None
    ) -> OptiSimulation:
        """
        Run an optimization.
        """
        attrs = {
            "maxit":maxit, "starting_date":starting_date,
            "ending_date":ending_date, "method":method,
            "transformation":transformation,
            "river_objective_function":river_objective_function,
            "selected_basins":selected_basins
        }
        kwargs = {}
        for key, value in attrs.items():
            if value is not None:
                kwargs[key] = value
            else:
                kwargs[key] = getattr(self.optimization_settings, key)
        opt = OptimizationSettings(**kwargs)
        
        if opt.maxit > 0:
            sim, err = self._m.run_optimization(opt._m)
            if err.getStat() != 0:
                raise RuntimeError(err.getMessage())
            return sim
        else:
            raise RuntimeError("0 iterations defined (maxit=0).")

    @wrap_property(ForecastSimulation)
    def run_forecast(
        self,
        emission_date: Optional[datetime.datetime] = None,
        scope: Union[int, float] = datetime.timedelta(1),
        year_members: Optional[list[int]] = None,
        correction: Optional[Literal["no", "halflife"]] = None,
        pumping_date: Optional[datetime.datetime] = None,
        quantiles_output: bool = False,
        quantiles: Optional[list[int]] = [10, 20, 50, 80, 90],
        norain: bool = False
    ) -> ForecastSimulation:
        """
        Run a forecast.
        """
        attrs = {
            "emission_date":emission_date, "scope":scope,
            "year_members":year_members,
            "correction":correction, "pumping_date":pumping_date,
            "quantiles_output":quantiles_output, "quantiles":quantiles,
            "norain":norain
        }
        kwargs = {}
        for key, value in attrs.items():
            if value is not None:
                kwargs[key] = value
            else:
                kwargs[key] = getattr(self.forecast_settings, key)
        fcast = ForecastSettings(**kwargs)
        sim, err = self._m.run_forecast(fcast._m)
        if err.getStat() != 0:
            raise RuntimeError(err.getMessage())
        return sim

    def get_input(
        self,
        variable: Literal[
            "rainfall", "pet", "snow", "temperature",
            "riverobs", "groundwaterobs",
            "riverpumping", "groundwaterpumping"
            ] = 'rainfall',
        header_type: Literal["id", "name"] = "name"
    ) -> pd.DataFrame:
        """
        Get input.
        """
        _check_literal(variable, [
            "rainfall", "pet", "snow", "temperature",
            "riverobs", "groundwaterobs",
            "riverpumping", "groundwaterpumping"
            ])
        _check_literal(header_type, ["id", "name"])
        ic = self.inputs
        if variable == 'rainfall':
            return self._input_to_dataframe(ic.rainfall, header_type)
        elif variable == 'pet':
            return self._input_to_dataframe(ic.pet, header_type)
        elif variable == 'snow':
            return self._input_to_dataframe(ic.snow, header_type)
        elif variable == 'temperature':
            return self._input_to_dataframe(ic.temperature, header_type)
        elif variable == 'riverobs':
            return self._input_to_dataframe(ic.riverobs, header_type, True)
        elif variable == 'groundwaterobs':
            return self._input_to_dataframe(ic.groundwaterobs, header_type, True)
        elif variable == 'riverpumping':
            return self._input_to_dataframe(ic.riverpumping, header_type)
        elif variable == 'groundwaterpumping':
            return self._input_to_dataframe(ic.groundwaterpumping, header_type)
        else:
            raise ValueError(f'Unknown keyword value {variable}.')

    @staticmethod
    def from_toml(path: str) -> Model:
        model = Model.__new__(Model)
        model._m = CModel()
        err = model._m.from_toml(path)
        if err.getStat() != 0:
            raise RuntimeError(err.getMessage())
        return model

    def to_toml(
        self,
        path: str,
        tree: Optional[Tree] = None,
    ) -> None:
        """
        Dump the model to a toml file.
        """
        if tree is None:
            tree = self.tree
        err = self._m.to_toml(path, tree._m)
        if err.getStat() != 0:
            raise RuntimeError(err.getMessage())

    def _input_to_dataframe(self, data, header_type, nan_nodata=False):
        columns = self._set_columns(header_type)
        if np.size(data.data) == 0:
            return pd.DataFrame()
        df = pd.DataFrame(
            data.data,
            index=data.dates,
            columns=columns
        )
        df.index.name = "dates"
        df.columns.name = "basins"
        if nan_nodata:
            df = df.where(df != data.nodata, np.nan)
        return df

    def _set_columns(self, header_type):
        c = self.tree.connection
        if header_type == 'id':
            columns = list(c.keys())
        elif header_type == 'name':
            columns = [self.tree.basins[i].name for i in range(len(c))]
        return columns
        
    @property
    @wrap_property(Tree)
    def tree(self) -> Tree:
        return self._m.getTree()
    
    @tree.setter
    def tree(self, v: Tree) -> None:
        self._m.setTree(v._m)

    @property
    @wrap_property(InputCollection)
    def inputs(self) -> InputCollection:
        return self._m.getInputs()
    
    @inputs.setter
    def inputs(self, v: InputCollection) -> None:
        e = self._m.setInputs(v._m)
        if e.getStat() != 0:
            raise RuntimeError(e.getMessage())

    @property
    @wrap_property(StatesCollection)
    def init_states(self) -> StatesCollection:
        return self._m.getInitStates()
    
    @init_states.setter
    def init_states(self, v: StatesCollection) -> None:
        e = self._m.setInitStates(v._m)
        # Error if shape of 1D states differs of nbasin tree
        if e.getStat() != 0:
            raise RuntimeError(e.getMessage())

    @property
    @wrap_property(SimulationSettings)
    def simulation_settings(self) -> SimulationSettings:
        return self._m.getSimulationSettings()
    
    @simulation_settings.setter
    def simulation_settings(self, v: SimulationSettings) -> None:
        e = self._m.setSimulationSettings(v._m)
        if e.getStat() != 0:
            raise RuntimeError(e.getMessage())

    @property
    @wrap_property(OptimizationSettings)
    def optimization_settings(self) -> OptimizationSettings:
        return self._m.getOptimizationSettings()
    
    @optimization_settings.setter
    def optimization_settings(self, v: OptimizationSettings) -> None:
        self._m.setOptimizationSettings(v._m)

    @property
    @wrap_property(ForecastSettings)
    def forecast_settings(self) -> ForecastSettings:
        return self._m.getForecastSettings()
    
    @forecast_settings.setter
    def forecast_settings(self, v: ForecastSettings) -> None:
        self._m.setForecastSettings(v._m)
#import pygardenia.core as pg
#
#def write_model(model, name):
#    model.tree.to_csv(f"{name}.csv")
#    model.input_collection.files.tree = f"{name}.csv"
#    model.to_toml(f"{name}.toml")

