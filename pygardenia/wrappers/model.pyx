import datetime
import numpy as np
cimport numpy as np
import pandas as pd

import pygardenia as pg

from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
from pygardenia.wrappers.datetime_f cimport Datetime_f
from pygardenia.wrappers.simulation.simulation cimport Simulation, ForecastSimulation, OptiSimulation
from pygardenia.wrappers.io.input_control cimport InputControl
from pygardenia.wrappers.parameters.optimization_options cimport OptimizationOptions
from pygardenia.wrappers.parameters.forecast_options cimport ForecastOptions
from pygardenia.wrappers.parameters.simulation_options cimport SimulationOptions
from pygardenia.wrappers.parameters.tree cimport Tree
from pygardenia.wrappers.states.states_control cimport StatesControl
cimport pygardenia.wrappers.records._keywords as _keywords
cimport pygardenia.wrappers.mod_main as mod_main
from pygardenia.wrappers.records.serde_error cimport ErrorType
cimport pygardenia.wrappers.model as wrapper
from pygardenia.wrappers._utils import _build_type, _check_datetime

cdef class Model(_BaseWrapperClass):
    __slots__ = (
        "tree", "input_control", "init_states", "simulation_options",
        "optimization_options", "forecast_options"
    )
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.model_alloc(&self._ptr)
    
    def __dealloc__(self):
        if self._alloc:
            wrapper.model_dealloc(&self._ptr)

    def __init__(
        self,
        tree,
        input_control,
        init_states=None,
        simulation_options=None,
    ):
        # Order of assignment is mandatory:
        # input_control and init_states depend on tree
        self.tree = _build_type(tree, Tree)
        self.input_control = _build_type(input_control, InputControl)
        if init_states is not None:
            if isinstance(init_states, (list, np.ndarray)):
                self.init_states = pg.StatesControl(states=init_states)
            else:
                self.init_states = _build_type(init_states, StatesControl)
        else:
            wrapper.model_set_default_init_states(&self._ptr)

        self.optimization_options = OptimizationOptions()
        self.forecast_options = ForecastOptions()

        if simulation_options is not None:
            self.simulation_options = _build_type(
                simulation_options, SimulationOptions
            )
        else:
            self.simulation_options = SimulationOptions()
    
    @staticmethod
    def from_toml(path):
        cdef Model model = Model.__new__(Model)
        cdef int len1 = len(path)
        wrapper.model_load_from_toml(
            &model._ptr, path.encode('utf-8'), &len1
        )
        error = ErrorType._no_alloc()
        mod_main.mod_main_get_error(&error._ptr)
        if error.stat != 0:
            raise RuntimeError(error.message.decode("utf-8"))
        return model

    def get_input(self, variable='rainfall', basin_id='id'):
        if variable == 'rainfall':
            return self._get_data(self.input_control.rainfall, basin_id)
        elif variable == 'pet':
            return self._get_data(self.input_control.pet, basin_id)
        elif variable == 'snow':
            return self._get_data(self.input_control.snow, basin_id)
        elif variable == 'temperature':
            return self._get_data(self.input_control.temperature, basin_id)
        elif variable == 'riverobs':
            return self._get_data(self.input_control.riverobs, basin_id, True)
        elif variable == 'groundwaterobs':
            return self._get_data(self.input_control.groundwaterobs, basin_id, True)
        elif variable == 'riverpumping':
            return self._get_data(self.input_control.riverpumping, basin_id)
        elif variable == 'groundwaterpumping':
            return self._get_data(self.input_control.groundwaterpumping, basin_id)
        else:
            raise ValueError(
                f'Value {variable} for keyword variable not allowed.'
            )

    def _get_data(self, data, basin_id, nan_nodata=False):
        columns = range(1, data.data.shape[1] + 1)
        if np.size(data.data) == 0:
            return pd.DataFrame()
        df = pd.DataFrame(
            data.data, index=data.dates, columns=columns
        )
        df.index.name = "date"
        df.columns.name = "columns"
        if nan_nodata:
            df = df.where(df != data.nodata, np.nan)
        return df

    def _check_basin_id(self, basin_id):
        if basin_id == 'id':
            columns = [self.tree.basins[i].id_basin for i in range(self.tree.nbasin)]
        elif basin_id == 'name':
            columns = [self.tree.basins[i].name for i in range(self.tree.nbasin)]
        else:
            raise ValueError(
                f'Value {basin_id} for keyword basin_id not allowed.'
            )
        return columns

    def to_toml(
        self,
        path,
        tree=None,
        ):
        if tree is None:
            tree = self.tree
        self._dump_to_toml(
            path.encode('utf-8'),
            tree,
        )
    
    def run_simulation(self):
        return self._run_simulation()

    def run_optimization(
        self,
        maxit=None,
        starting_date=None,
        ending_date=None,
        method=None,
        transformation=None,
        objective_function=None,
        selected_basins=None
        ):
        attrs = {
            "maxit":maxit, "starting_date":starting_date,
            "ending_date":ending_date, "method":method,
            "transformation":transformation,
            "objective_function":objective_function,
            "selected_basins":selected_basins
        }
        kwargs = {}
        for key, value in attrs.items():
            if value is not None:
                kwargs[key] = value
            else:
                kwargs[key] = getattr(self.optimization_options, key)
        opt = OptimizationOptions(**kwargs)
        
        if opt.maxit > 0:
            sim = self._run_optimization(opt)
            return sim
        else:
            raise RuntimeError("0 iterations defined (maxit=0).")

    def run_forecast(
        self,
        emission_date=None,
        scope=datetime.timedelta(1),
        year_members=None,
        correction=None,
        pumping_date=None,
        quantiles_output=False,
        quantiles=np.array([10, 20, 50, 80, 90]),
        norain=False
    ):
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
                kwargs[key] = getattr(self.forecast_options, key)
        fcast = ForecastOptions(**kwargs)
        return self._run_forecast(fcast)
    
    @property
    def input_control(self):
        var = InputControl._no_alloc()
        wrapper.model_get_input_control(&self._ptr, &var._ptr)
        return var
    
    @input_control.setter
    def input_control(self, InputControl var):
        wrapper.model_set_input_control(&self._ptr, &var._ptr)
        error = ErrorType._no_alloc()
        mod_main.mod_main_get_error(&error._ptr)
        if error.stat != 0:
            raise RuntimeError(error.message.decode("utf-8"))

    @property
    def init_states(self):
        var = StatesControl._no_alloc()
        wrapper.model_get_init_states(&self._ptr, &var._ptr)
        return var
    
    @init_states.setter
    def init_states(self, StatesControl var):
        wrapper.model_set_init_states(&self._ptr, &var._ptr)
        error = ErrorType._no_alloc()
        mod_main.mod_main_get_error(&error._ptr)
        if error.stat != 0:
            raise RuntimeError(error.message.decode("utf-8"))

    @property
    def tree(self):
        var = Tree._no_alloc()
        wrapper.model_get_tree(&self._ptr, &var._ptr)
        var._set_id_name_basins()
        return var
    
    @tree.setter
    def tree(self, Tree var):
        wrapper.model_set_tree(&self._ptr, &var._ptr)

    @property
    def optimization_options(self):
        var = OptimizationOptions._no_alloc()
        wrapper.model_get_opt(&self._ptr, &var._ptr)
        return var
    
    @optimization_options.setter
    def optimization_options(self, OptimizationOptions var):
        wrapper.model_set_opt(&self._ptr, &var._ptr)
    
    @property
    def forecast_options(self):
        var = ForecastOptions._no_alloc()
        wrapper.model_get_forecast_options(&self._ptr, &var._ptr)
        return var
    
    @forecast_options.setter
    def forecast_options(self, ForecastOptions var):
        wrapper.model_set_forecast_options(&self._ptr, &var._ptr)

    @property
    def simulation_options(self):
        var = SimulationOptions._no_alloc()
        wrapper.model_get_simulation_options(&self._ptr, &var._ptr)
        return var
    
    @simulation_options.setter
    def simulation_options(self, SimulationOptions var):
        wrapper.model_set_simulation_options(&self._ptr, &var._ptr)
        error = ErrorType._no_alloc()
        mod_main.mod_main_get_error(&error._ptr)
        if error.stat != 0:
            raise RuntimeError(error.message.decode("utf-8"))

    def _run_simulation(self):
        sim = Simulation()
        wrapper.model_run_simulation(&self._ptr, &sim._ptr)
        error = ErrorType._no_alloc()
        mod_main.mod_main_get_error(&error._ptr)
        if error.stat != 0:
            raise RuntimeError(error.message.decode("utf-8"))
        return sim

    def _run_optimization(self, OptimizationOptions opt):
        sim = OptiSimulation()
        wrapper.model_run_optimization(&self._ptr, &sim._ptr, &opt._ptr)
        error = ErrorType._no_alloc()
        mod_main.mod_main_get_error(&error._ptr)
        if error.stat != 0:
            raise RuntimeError(error.message.decode("utf-8"))
        return sim

    def _run_forecast(self, ForecastOptions fcast):
        sim = ForecastSimulation()
        wrapper.model_run_forecast(&self._ptr, &sim._ptr, &fcast._ptr)
        error = ErrorType._no_alloc()
        mod_main.mod_main_get_error(&error._ptr)
        if error.stat != 0:
            raise RuntimeError(error.message.decode("utf-8"))
        return sim
    
    def _dump_to_toml(self, char* file_toml, Tree tree):
        cdef int len1 = len(file_toml)
        wrapper.model_dump_to_toml(&self._ptr, file_toml, &tree._ptr, &len1)
