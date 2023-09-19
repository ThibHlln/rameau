from pygardenia.wrappers.tree cimport Tree
from pygardenia.wrappers.output_control cimport OutputControl
cimport pygardenia.wrappers.simulation as wrapper

cdef class Simulation:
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
    