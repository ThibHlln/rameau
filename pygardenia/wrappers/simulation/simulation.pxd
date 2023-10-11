from pygardenia.wrappers._base_wrapper_class cimport BaseWrapperClass

cdef class Simulation(BaseWrapperClass):
    @staticmethod
    cdef Simulation _no_alloc()

cdef class OptiSimulation(Simulation):
    @staticmethod
    cdef OptiSimulation _no_alloc()

cdef class ForecastSimulation(OptiSimulation):
    @staticmethod
    cdef ForecastSimulation _no_alloc()

cdef extern from '':
    cdef void forecast_simulation_alloc(void *ptr)
    cdef void forecast_simulation_dealloc(void *ptr)
    cdef void opti_simulation_alloc(void *ptr)
    cdef void opti_simulation_dealloc(void *ptr)
    cdef void simulation_alloc(void *ptr)
    cdef void simulation_dealloc(void *ptr)
    cdef void simulation_set_name(void *ptr, char *name)
    cdef void simulation_get_name(void *ptr, char *name)
    cdef void simulation_set_basin_tree(void *ptr, void *ptr1)
    cdef void simulation_get_basin_tree(void *ptr, void *ptr1)
    cdef void simulation_get_output_control(void *ptr, void *ptr1)
    cdef void forecast_simulation_get_forecast_output_control(void *ptr, void *ptr1)
    cdef void forecast_simulation_get_forecast_options(void *ptr, void *ptr1)
    cdef void opti_simulation_get_optimization(void *ptr, void *ptr1)
