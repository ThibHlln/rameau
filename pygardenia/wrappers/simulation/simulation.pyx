from pygardenia.wrappers._base_wrapper_class cimport BaseWrapperClass
from pygardenia.wrappers.parameters.tree cimport Tree
from pygardenia.wrappers.parameters.forecast_options cimport ForecastOptions
from pygardenia.wrappers.parameters.optimization cimport Optimization
from pygardenia.wrappers.io.output_control cimport OutputControl
from pygardenia.wrappers.forecast.forecast_output_control cimport ForecastOutputControl
cimport pygardenia.wrappers.simulation.simulation as wrapper

cdef class Simulation(BaseWrapperClass):
    __slots__ = (
        "name", "tree", "output_control"
    )
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.simulation_alloc(&self._ptr)
    
    def __dealloc__(self):
        if self._alloc:
            wrapper.simulation_dealloc(&self._ptr)
        
    @staticmethod
    cdef Simulation _no_alloc():
        cdef Simulation wrapper = Simulation.__new__(Simulation, _alloc=False)
        return wrapper

    @property
    def name(self):
        cdef char var[1001]
        wrapper.simulation_get_name(&self._ptr, var)
        return var.decode("utf-8")

    @name.setter
    def name(self, var1):
        cdef char var[1001]
        var = var1.decode('utf-8')
        wrapper.simulation_get_name(&self._ptr, var)
    
    @property
    def tree(self):
        var = Tree._no_alloc()
        wrapper.simulation_get_basin_tree(&self._ptr, &var._ptr)
        return var
    
    @tree.setter
    def tree(self, Tree var):
        wrapper.simulation_set_basin_tree(&self._ptr, &var._ptr)

    @property
    def output_control(self):
        var = OutputControl._no_alloc()
        wrapper.simulation_get_output_control(&self._ptr, &var._ptr)
        return var

cdef class OptiSimulation(Simulation):
    __slots__ = (
        "name", "tree", "output_control", "optimization"
    )
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.opti_simulation_alloc(&self._ptr)

    @staticmethod
    cdef OptiSimulation _no_alloc():
        cdef OptiSimulation wrapper = OptiSimulation.__new__(OptiSimulation, _alloc=False)
        return wrapper
    
    @property
    def optimization(self):
        var = Optimization._no_alloc()
        wrapper.opti_simulation_get_optimization(&self._ptr, &var._ptr)
        return var

cdef class ForecastSimulation(OptiSimulation):
    __slots__ = (
        "name", "tree", "output_control",
        "optimization", "forecast_options",
        "forecast_output_control"
    )
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.forecast_simulation_alloc(&self._ptr)

    @staticmethod
    cdef ForecastSimulation _no_alloc():
        cdef ForecastSimulation wrapper = ForecastSimulation.__new__(ForecastSimulation, _alloc=False)
        return wrapper

    @property
    def forecast_output_control(self):
        var = ForecastOutputControl._no_alloc()
        wrapper.forecast_simulation_get_forecast_output_control(&self._ptr, &var._ptr)
        return var

    @property
    def forecast_options(self):
        var = ForecastOptions._no_alloc()
        wrapper.forecast_simulation_get_forecast_options(&self._ptr, &var._ptr)
        return var
    