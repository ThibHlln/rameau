cdef class Simulation:
    cdef void *_ptr
    cdef bint _destroy 

cdef extern:
    cdef void simulation_alloc(void *ptr)
    cdef void simulation_dealloc(void *ptr)
    cdef void simulation_set_name(void *ptr, char *name)
    cdef void simulation_get_name(void *ptr, char *name)
    cdef void simulation_set_basin_tree(void *ptr, void *ptr1)
    cdef void simulation_get_basin_tree(void *ptr, void *ptr1)
    cdef void simulation_get_output_control(void *ptr, void *ptr1)
