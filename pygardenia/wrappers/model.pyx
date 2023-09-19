from pygardenia.wrappers.simulation cimport Simulation
from pygardenia.wrappers.input_control cimport InputControl
from pygardenia.wrappers.optimization cimport Optimization
from pygardenia.wrappers.forecast cimport Forecast
from pygardenia.wrappers.tree cimport Tree
from pygardenia.wrappers.mod_main cimport mod_main_get_error
from pygardenia.wrappers.tree cimport Tree
from pygardenia.wrappers.serde_error cimport ErrorType
cimport pygardenia.wrappers.model as wrapper
from pygardenia.wrappers._utils import _construct_type
from libc.stdlib cimport malloc, free

cdef class Model:
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.model_alloc(&self._ptr)
    
    def __dealloc__(self):
        if self._alloc:
            wrapper.model_dealloc(&self._ptr)

    def __init__(self, tree, input_control, opt=None, forecast=None):
        self.tree = _construct_type(tree, Tree)
        self.input_control = _construct_type(input_control, InputControl)
        if opt is not None:
            self.opt = _construct_type(opt, Optimization)
        else:
            self.opt = Optimization()
        if forecast is not None:
            self.forecast = _construct_type(forecast, Forecast)
        else:
            self.forecast = Forecast()

    @staticmethod
    cdef Model _no_alloc():
        cdef Model wrapper = Model.__new__(Model, _alloc=False)
        return wrapper
    
    def run_simulation(self, name):
        return self._run_simulation(name.encode("utf-8"))

    def run_optimization(self, name):
        if self.opt.maxit > 0:
            return self._run_optimization(name.encode("utf-8"))
        else:
            raise RuntimeError("0 iterations defined (maxit=0).")

    def run_forecast(self, name):
        return self._run_forecast(name.encode("utf-8"))
    
    @property
    def input_control(self):
        var = InputControl._no_alloc()
        wrapper.model_get_input_control(&self._ptr, &var._ptr)
        return var
    
    @input_control.setter
    def input_control(self, InputControl var):
        wrapper.model_set_input_control(&self._ptr, &var._ptr)

    @property
    def tree(self):
        var = Tree._no_alloc()
        wrapper.model_get_tree(&self._ptr, &var._ptr)
        return var
    
    @tree.setter
    def tree(self, Tree var):
        wrapper.model_set_tree(&self._ptr, &var._ptr)

    @property
    def opt(self):
        var = Optimization._no_alloc()
        wrapper.model_get_opt(&self._ptr, &var._ptr)
        return var
    
    @opt.setter
    def opt(self, Optimization var):
        wrapper.model_set_opt(&self._ptr, &var._ptr)
    
    @property
    def forecast(self):
        var = Forecast._no_alloc()
        wrapper.model_get_forecast(&self._ptr, &var._ptr)
        return var
    
    @forecast.setter
    def forecast(self, Forecast var):
        wrapper.model_set_forecast(&self._ptr, &var._ptr)

    def _run_simulation(self, char name[1001]):
        sim = Simulation()
        wrapper.model_run_simulation(&self._ptr, name, &sim._ptr)
        error = ErrorType._no_alloc()
        mod_main_get_error(&error._ptr)
        if error.stat != 0:
            raise RuntimeError(error.message.decode("utf-8"))
        return sim

    def _run_optimization(self, char name[1001]):
        sim = Simulation()
        wrapper.model_run_optimization(&self._ptr, name, &sim._ptr)
        error = ErrorType._no_alloc()
        mod_main_get_error(&error._ptr)
        if error.stat != 0:
            raise RuntimeError(error.message.decode("utf-8"))
        return sim

    def _run_forecast(self, char name[1001]):
        sim = Simulation()
        wrapper.model_run_forecast(&self._ptr, name, &sim._ptr)
        error = ErrorType._no_alloc()
        mod_main_get_error(&error._ptr)
        if error.stat != 0:
            raise RuntimeError(error.message.decode("utf-8"))
        return sim
    
    def dump_to_toml(self, file_toml, char name[1001], Tree tree, encoding='utf-8'):
        file_toml = bytes(file_toml, encoding=encoding)
        cdef int len1 = len(file_toml)
        wrapper.model_dump_to_toml(&self._ptr, file_toml, name, &tree._ptr, &len1)
