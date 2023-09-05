from pygardenia.wrappers.tree cimport Tree
from pygardenia.wrappers.output_control cimport OutputControl

cdef class Simulation:
    def __cinit__(self, bint alloc = True, **kwargs):
        if alloc:
            simulation_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False
    
    def __dealloc__(self):
        if self._destroy:
            simulation_dealloc(&self._ptr)
        
    @property
    def name(self):
        cdef char var[1000+1]
        simulation_get_name(&self._ptr, var)
        return var.encode("utf-8")

    @name.setter
    def name(self, var1):
        cdef char var[1000+1]
        var = var1.decode('utf-8')
        simulation_get_name(&self._ptr, var)
    
    @property
    def tree(self):
        cdef void* ptr1
        simulation_get_basin_tree(&self._ptr, &ptr1)
        var = Tree(alloc=False)
        var._ptr = ptr1
        return var
    
    @tree.setter
    def tree(self, Tree var):
        simulation_set_basin_tree(&self._ptr, &var._ptr)

    @property
    def output_control(self):
        cdef void *ptr1
        simulation_get_output_control(&self._ptr, &ptr1)
        var = OutputControl(alloc=False)
        var._ptr = ptr1
        return var
    