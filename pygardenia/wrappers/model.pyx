import datetime
import numpy as np
cimport numpy as np

import pygardenia as pg

from pygardenia.wrappers._base_wrapper_class cimport BaseWrapperClass
from pygardenia.wrappers.datetime_f cimport Datetime_f
from pygardenia.wrappers.simulation.simulation cimport Simulation, ForecastSimulation, OptiSimulation
from pygardenia.wrappers.io.input_control cimport InputControl
from pygardenia.wrappers.parameters.optimization cimport Optimization
from pygardenia.wrappers.parameters.forecast_options cimport ForecastOptions
from pygardenia.wrappers.parameters.tree cimport Tree
from pygardenia.wrappers.states.states_control cimport StatesControl
cimport pygardenia.wrappers.mod_main as mod_main
from pygardenia.wrappers.records.serde_error cimport ErrorType
cimport pygardenia.wrappers.model as wrapper
from pygardenia.wrappers._utils import _build_type, _check_datetime

cdef class Model(BaseWrapperClass):
    __slots__ = (
        "tree", "input_control", "init_states",
        "starting_date", "optimization", "forecast_options"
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
        starting_date=None
    ):
        # Order of assignment is mandatory:
        # input_control and init_states depend on tree
        self.tree = _build_type(tree, pg.Tree)
        self.input_control = _build_type(input_control, pg.InputControl)
        if init_states is not None:
            if isinstance(init_states, (list, np.ndarray)):
                self.init_states = pg.StatesControl(states=init_states)
            else:
                self.init_states = _build_type(init_states, pg.StatesControl)
        else:
            wrapper.model_set_default_init_states(&self._ptr)

        if starting_date is not None:
            _check_datetime(starting_date)
            self.starting_date = starting_date
        else:
            wrapper.model_set_default_starting_date(&self._ptr)

        self.optimization = pg.Optimization()
        self.forecast_options = pg.ForecastOptions()
    
    @staticmethod
    cdef Model _no_alloc():
        cdef Model wrapper = Model.__new__(Model, _alloc=False)
        return wrapper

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

    def to_toml(
        self,
        path,
        name='simulation',
        tree=None,
        ):
        if tree is None:
            tree = self.tree
        self._dump_to_toml(
            path.encode('utf-8'),
            tree,
            name.encode('utf-8'),
        )
    
    def run_simulation(self, name):
        return self._run_simulation(name.encode("utf-8"))

    def run_optimization(
        self,
        name,
        maxit=None,
        cycles=None,
        starting_date=None,
        ending_date=None,
        method=None,
        transformation=None,
        objective_function=None
        ):
        attrs = {
            "maxit":maxit, "cycles":cycles, "starting_date":starting_date,
            "ending_date":ending_date, "method":method,
            "transformation":transformation,
            "objective_function":objective_function
        }
        kwargs = {}
        for key, value in attrs.items():
            if value is not None:
                kwargs[key] = value
            else:
                kwargs[key] = getattr(self.optimization, key)
        opt = Optimization(**kwargs)
        
        if opt.maxit > 0:
            sim = self._run_optimization(name.encode("utf-8"), opt)
            return sim
        else:
            raise RuntimeError("0 iterations defined (maxit=0).")

    def run_forecast(
        self,
        name,
        emission_date=None,
        scope=datetime.timedelta(1),
        input_control=None,
        year_members=None,
        correction=None,
        ):
        if year_members is None:
            if input_control is None:
                year_members = np.unique(
                    self.input_control.rainfall.dates.year
                )[:-1]
            else:
                year_members = np.unique(
                    input_control.rainfall.dates.year
                )[:-1]

        attrs = {
            "emission_date":emission_date, "scope":scope,
            "input_control":input_control, "year_members":year_members,
            "correction":correction
        }
        kwargs = {}
        for key, value in attrs.items():
            if value is not None:
                kwargs[key] = value
            else:
                kwargs[key] = getattr(self.forecast_options, key)
        fcast = ForecastOptions(**kwargs)
        return self._run_forecast(name.encode("utf-8"), fcast)
    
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
    def starting_date(self):
        date = Datetime_f._no_alloc()
        wrapper.model_get_starting_date(&self._ptr, &date._ptr)
        return date.getDatetime()
        
    @starting_date.setter
    def starting_date(self, date):
        date_f = Datetime_f()
        date_f.setDatetime(date)
        wrapper.model_set_starting_date(&self._ptr, &date_f._ptr)
        error = ErrorType._no_alloc()
        mod_main.mod_main_get_error(&error._ptr)
        if error.stat != 0:
            raise RuntimeError(error.message.decode("utf-8"))

    @property
    def tree(self):
        var = Tree._no_alloc()
        wrapper.model_get_tree(&self._ptr, &var._ptr)
        return var
    
    @tree.setter
    def tree(self, Tree var):
        wrapper.model_set_tree(&self._ptr, &var._ptr)

    @property
    def optimization(self):
        var = Optimization._no_alloc()
        wrapper.model_get_opt(&self._ptr, &var._ptr)
        return var
    
    @optimization.setter
    def optimization(self, Optimization var):
        wrapper.model_set_opt(&self._ptr, &var._ptr)
    
    @property
    def forecast_options(self):
        var = ForecastOptions._no_alloc()
        wrapper.model_get_forecast_options(&self._ptr, &var._ptr)
        return var
    
    @forecast_options.setter
    def forecast_options(self, ForecastOptions var):
        wrapper.model_set_forecast_options(&self._ptr, &var._ptr)

    def _run_simulation(self, char name[1001]):
        sim = Simulation()
        wrapper.model_run_simulation(&self._ptr, name, &sim._ptr)
        error = ErrorType._no_alloc()
        mod_main.mod_main_get_error(&error._ptr)
        if error.stat != 0:
            raise RuntimeError(error.message.decode("utf-8"))
        return sim

    def _run_optimization(self, char name[1001], Optimization opt):
        sim = OptiSimulation()
        wrapper.model_run_optimization(&self._ptr, name, &sim._ptr, &opt._ptr)
        error = ErrorType._no_alloc()
        mod_main.mod_main_get_error(&error._ptr)
        if error.stat != 0:
            raise RuntimeError(error.message.decode("utf-8"))
        return sim

    def _run_forecast(self, char name[1001], ForecastOptions fcast):
        sim = ForecastSimulation()
        if fcast.input_control is not None:
            wrapper.model_set_inputc_forecast(&self._ptr, &fcast.input_control._ptr)
        else:
            wrapper.model_set_default_inputc_forecast(&self._ptr)
        wrapper.model_run_forecast(&self._ptr, name, &sim._ptr, &fcast._ptr)
        error = ErrorType._no_alloc()
        mod_main.mod_main_get_error(&error._ptr)
        if error.stat != 0:
            raise RuntimeError(error.message.decode("utf-8"))
        return sim
    
    def _dump_to_toml(self, char* file_toml, Tree tree, char name[1001]):
        cdef int len1 = len(file_toml)
        wrapper.model_dump_to_toml(&self._ptr, file_toml, name, &tree._ptr, &len1)
