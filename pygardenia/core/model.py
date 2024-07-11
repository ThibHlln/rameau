"""
Pygardenia model.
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
from pygardenia.core._abstract_wrapper import AbstractWrapper
from pygardenia.core._utils import _build_type, wrap_property

from pygardenia._typing import MethodType, TransformationType, ObjFunctionType

class Model(AbstractWrapper):
    """
    Define a pygardenia model.
    
    Parameters
    ----------
    tree: dict or `Tree`
        Watershed connection tree.

    inputs: dict or `InputCollection`
        Model input data.

    init_states: dict or `StatesCollection`, optional
        Model initial states.

    simulation_settings: dict or `SimulationSettings`, optional
        Settings related to an simulation run.

    optimization_settings: dict or `OptimizationSettings`, optional
        Settings related to an optimization run.

    forecast_settings: dict or `ForecastSettings`, optional
        Settings related to a forecast run.
    
    Returns
    -------
    `Model`

    Examples
    --------
    Constructing model from `Tree` and `InputCollection`.

    >>> data = np.array([0.1, 0.2, 0.3])
    >>> model = pg.Model(
    ...     tree=pg.Tree(watersheds=[{}]),
    ...     inputs=pg.inputs.InputCollection(rainfall=data, pet=data)
    ... )
    >>> model.inputs.rainfall.data
    array([[0.1],
           [0.2],
           [0.3]], dtype=float32)

    Constructing model from `dict`.

    >>> model = pg.Model(
    ...     tree=dict(watersheds=[{}]),
    ...     inputs=dict(rainfall=data, pet=data)
    ... )
    >>> model.inputs.rainfall.data
    array([[0.1],
           [0.2],
           [0.3]], dtype=float32)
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
            if isinstance(init_states, list):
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
        Start a simulation run.

        Returns
        -------
        `Simulation`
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
        method: MethodType = None,
        transformation: TransformationType = None,
        river_objective_function: ObjFunctionType = None,
        selected_watersheds: Optional[list[int]] = None,
        verbose = None
    ) -> OptiSimulation:
        """
        Start an optimisation run.

        Parameters
        ----------

        maxit: `int`, optional
            Number of iterations for the optimisation algorithm.

        starting_date: `datetime.datetime`, optional
            The date and time defining the start of the period to consider
            in the input data for the optimisation run.

        ending_date: `datetime.datetime`, optional
            The date and time defining the end of the period to consider
            in the input data for the optimisation run.

        method: `str`, optional
            The approach to use when several gauged watersheds need to
            be considered in the optimisation run. This is typically the
            case when several independent watersheds are considered at
            once (i.e. batch of lumped watersheds), or when a watershed is
            considered as a collection of interconnected sub-watersheds
            (i.e. semi-distributed watershed).

            =================  =========================================
            method             description
            =================  =========================================
            ``'all'``          All the gauged watersheds are optimised
                               at once. This method is only recommended
                               for a single lumped watershed or for a
                               semi-distributed watershed. This is the
                               default method.

            ``'independent'``  The gauged watersheds are optimised one
                               after another, based on the order they
                               are provided in the `Tree`. The optimised
                               parameter values are sustained between
                               the optimisation iterations. This method
                               is only recommended for a batch of lumped
                               watersheds.

            ``'strahler'``     All the gauged locations with the same
                               Strahler order are grouped and considered
                               together. The optimisation is performed
                               sequentially for each group based on
                               increasing Strahler order. This method is
                               only recommended for a semi-distributed
                               watershed.
            =================  =========================================

        transformation: `str`, optional
            The function to apply to transform the observed and predicted
            river flow (Q) before computing the objective function.

            =================  =========================================
            transformation     description
            =================  =========================================
            ``'no'``           No transformation is performed. This is
                               the default behaviour.

            ``'square root'``  The square root function f(Q) = √Q is
                               applied.

            ``'inverse'``      The reciprocal function f(Q) = 1/Q is
                               applied.

            ``'fifth root'``   The fifth root function f(Q) = ⁵√Q is
                               applied.

            ``'log'``          The natural logarithm function
                               f(Q) = ln(Q) is applied.
            =================  =========================================

        river_objective_function: `str`, optional
            The objective function to use to compare the observed and
            predicted river flow.

            =========================  ===================================
            river_objective_function   description
            =========================  ===================================
            ``'nse'``                  The Nash-Sutcliffe Efficiency
                                       (NSE) metric is used
                                       :cite:p:`1970:nash_river`.

            ``'kge'``                  The original Kling-Gupta
                                       efficiency (KGE) metric is used
                                       :cite:p:`2009:gupta_decomposition`.

            ``'kge_2012'``             The modified Kling-Gupta
                                       efficiency (KGE\') metric is used
                                       :cite:p:`2012:kling_runoff`.
            =========================  ===================================

        selected_watersheds: `list` or `int`, optional
            The indices of the watersheds to consider in the
            optimisation run. The indices relate to those in the
            sequence of watersheds specified in the `Tree`. If not
            provided, all gauged watersheds are considered.

        verbose: `bool`, optional
            Whether to display information for each step of the
            optimisation process. If not provided, no information is
            displayed.

        Returns
        -------

        `OptiSimulation`

        """
        attrs = {
            "maxit":maxit, "starting_date":starting_date,
            "ending_date":ending_date, "method":method,
            "transformation":transformation,
            "river_objective_function":river_objective_function,
            "selected_watersheds":selected_watersheds,
            "verbose":verbose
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
        scope: Optional[datetime.timedelta] = None,
        year_members: Optional[list[int]] = None,
        correction: Optional[Literal["no", "halflife", "enkf"]] = None,
        pumping_date: Optional[datetime.datetime] = None,
        quantiles_output: bool = None,
        quantiles: Optional[list[int]] = None,
        norain: bool = None
    ) -> ForecastSimulation:
        """
        Start a forecast run.

        Parameters
        ----------

        emission_date: `datetime.datetime`, optional
            The date and time for which to issue a forecast.

        scope: `datetime.timedelta`, optional
            The duration for which to issue a forecast. If not provided,
            set to one day.

        year_members: `list` or `ìnt`, optional
            The years to consider to form the forecast ensemble members.
            If not provided, all years in record are considered.

        correction: `str`, optional
            The approach to use to correct the initial conditions
            before issuing a forecast.

            =================  =========================================
            correction         description
            =================  =========================================
            ``'no'``           No correction is performed. This is
                               the default behaviour.

            ``'halflife'``     A correction using the observation
                               of the forecast variable on the issue
                               date is applied and then the correction
                               is gradually softened overtime based on
                               a half-life parameter.

            ``'enkf'``         A correction using an ensemble Kalman
                               filter approach is used (experimental).
            =================  =========================================

        pumping_date: `datetime.datetime`, optional

        quantiles_output: `bool`, optional
            Whether to reduce the forecast ensemble members to specific
            climatology quantiles. If not provided, all years in record
            or years specified via the ``year_members`` parameter are
            considered. The quantiles can be chosen via the ``quantiles``
            parameter.

        quantiles: `list` or `int`, optional
            The climatology percentiles to include in the forecast ensemble
            members. Only considered if ``quantiles_output`` is set to
            `True`. By default, the percentiles computed are 10, 20, 50,
            80, and 90.

        norain: `bool`, optional
            Whether to include an extra ensemble member corresponding to
            a completely rain-free year. By default, this member is not
            included in the forecast output.

        Returns
        -------

        `ForecastSimulation`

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
        Get model input data.

        Parameters
        ----------

        variable: `str`, optional
            The model input variable to retrieve.

            ======================== =======================================
            variable                 description
            ======================== =======================================
            ``'rainfall'``           The model input rainfall data.

            ``'pet'``                The model input |PET| data.

            ``'snow'``               The model input snow data.

            ``'temperature'``        The model input temperature data.

            ``'riverobs'``           The river flow observation data.

            ``'groundwaterobs'``     The groundwater level observation data.

            ``'riverpumping'``       The river pumping data.

            ``'groundwaterpumping'`` The Groundwater pumping data.
            ======================== =======================================

        header_type: `str`, optional
            The header type of the returned `DataFrame`.

            ============ ==========================================
            header_type  description
            ============ ==========================================
            ``'id'``     The header corresponds to the watershed
                         identifiers as they were provided to build
                         the `Tree`.

            ``'name'``   The header corresponds to the watershed 
                         names.
            ============ ==========================================

        Returns
        -------
        `DataFrame`
        """
        _check_literal(
            variable,
            [
                "rainfall", "pet", "snow", "temperature",
                "riverobs", "groundwaterobs",
                "riverpumping", "groundwaterpumping"
            ]
        )
        _check_literal(header_type, ["id", "name"])
        return self._input_to_dataframe(
            getattr(self.inputs, variable), header_type, True
        )

    @staticmethod
    def from_toml(path: str) -> Model:
        """
        Load a model from a TOML file.

        Parameters
        ----------

        path: str
            TOML file path.
        """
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
        Dump the model to a TOML file.

        Parameters
        ----------
        path: str
            TOML file path.

        tree: `Tree`, optional
            The `Tree` object to write in the toml file. If None, write the
            `Tree` object associated to the `tree` model attribute.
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
        df.columns.name = "watersheds"
        if nan_nodata:
            df = df.where(df != data.nodata, np.nan)
        return df

    def _set_columns(self, header_type):
        c = self.tree.connection
        if header_type == 'id':
            columns = list(c.keys())
        elif header_type == 'name':
            columns = [self.tree.watersheds[i].name for i in range(len(c))]
        return columns
        
    @property
    @wrap_property(Tree)
    def tree(self) -> Tree:
        """
        Watershed connection tree of the model.

        Returns
        -------
        `Tree`
        """
        return self._m.getTree()
    
    @tree.setter
    def tree(self, v: Tree) -> None:
        self._m.setTree(v._m)

    @property
    @wrap_property(InputCollection)
    def inputs(self) -> InputCollection:
        """
        Model input data.

        Returns
        -------
        `InputCollection`
        """
        return self._m.getInputs()
    
    @inputs.setter
    def inputs(self, v: InputCollection) -> None:
        e = self._m.setInputs(v._m)
        if e.getStat() != 0:
            raise RuntimeError(e.getMessage())

    @property
    @wrap_property(StatesCollection)
    def init_states(self) -> StatesCollection:
        """
        Model initial states.

        Returns
        -------
        `StatesCollection`
        """
        return self._m.getInitStates()
    
    @init_states.setter
    def init_states(self, v: StatesCollection) -> None:
        e = self._m.setInitStates(v._m)
        # Error if shape of 1D states differs of nwatershed tree
        if e.getStat() != 0:
            raise RuntimeError(e.getMessage())

    @property
    @wrap_property(SimulationSettings)
    def simulation_settings(self) -> SimulationSettings:
        """
        Settings related to a simulation run.

        Returns
        -------
        `SimulationSettings`
        """
        return self._m.getSimulationSettings()
    
    @simulation_settings.setter
    def simulation_settings(self, v: SimulationSettings) -> None:
        e = self._m.setSimulationSettings(v._m)
        if e.getStat() != 0:
            raise RuntimeError(e.getMessage())

    @property
    @wrap_property(OptimizationSettings)
    def optimization_settings(self) -> OptimizationSettings:
        """
        Settings related to an optimisation run.

        Returns
        -------

        `OptimizationSettings`
        """
        return self._m.getOptimizationSettings()
    
    @optimization_settings.setter
    def optimization_settings(self, v: OptimizationSettings) -> None:
        self._m.setOptimizationSettings(v._m)

    @property
    @wrap_property(ForecastSettings)
    def forecast_settings(self) -> ForecastSettings:
        """
        Settings related to a forecast run.

        Returns
        -------

        `ForecastSettings`
        """
        return self._m.getForecastSettings()
    
    @forecast_settings.setter
    def forecast_settings(self, v: ForecastSettings) -> None:
        self._m.setForecastSettings(v._m)
