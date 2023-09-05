from pygardenia.wrappers.simulation cimport Simulation
from pygardenia.wrappers.input_control cimport InputControl
from pygardenia.wrappers.optimization cimport Optimization
from pygardenia.wrappers.forecast cimport Forecast
from pygardenia.wrappers.mod_main cimport mod_main_get_error
from pygardenia.wrappers.tree cimport Tree
from pygardenia.wrappers.serde_error cimport ErrorType

cdef class Model:
    def __cinit__(self, bint alloc = True, **kwargs):
        if alloc:
            model_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False
    
    def __dealloc__(self):
        if self._destroy:
            model_dealloc(&self._ptr)
    
    @property
    def input_control(self):
        cdef void* ptr1
        model_get_input_control(&self._ptr, &ptr1)
        var = InputControl(alloc=False)
        var._ptr = ptr1
        return var
    
    @input_control.setter
    def input_control(self, InputControl var):
        model_set_input_control(&self._ptr, &var._ptr)

    @property
    def tree(self):
        cdef void* ptr1
        model_get_tree(&self._ptr, &ptr1)
        var = Tree(alloc=False)
        var._ptr = ptr1
        return var
    
    @tree.setter
    def tree(self, Tree var):
        model_set_tree(&self._ptr, &var._ptr)

    @property
    def opt(self):
        cdef void* ptr1
        model_get_opt(&self._ptr, &ptr1)
        var = Optimization(alloc=False)
        var._ptr = ptr1
        return var
    
    @opt.setter
    def opt(self, Optimization var):
        model_set_opt(&self._ptr, &var._ptr)
    
    @property
    def forecast(self):
        cdef void* ptr1
        model_get_forecast(&self._ptr, &ptr1)
        var = Forecast(alloc=False)
        var._ptr = ptr1
        return var
    
    @forecast.setter
    def forecast(self, Forecast var):
        model_set_forecast(&self._ptr, &var._ptr)

    def _run_simulation(self, char name[1000+1]):
        sim = Simulation()
        model_run_simulation(&self._ptr, name, &sim._ptr)
        error = ErrorType(alloc=False)
        mod_main_get_error(&error._ptr)
        if error.stat != 0:
            raise RuntimeError(error.message.decode("utf-8"))
        return sim

    def _run_optimization(self, char name[1000+1]):
        sim = Simulation()
        model_run_optimization(&self._ptr, name, &sim._ptr)
        error = ErrorType(alloc=False)
        mod_main_get_error(&error._ptr)
        if error.stat != 0:
            raise RuntimeError(error.message.decode("utf-8"))
        return sim

    def _run_forecast(self, char name[1000+1]):
        sim = Simulation()
        model_run_forecast(&self._ptr, name, &sim._ptr)
        error = ErrorType(alloc=False)
        mod_main_get_error(&error._ptr)
        if error.stat != 0:
            raise RuntimeError(error.message.decode("utf-8"))
        return sim
