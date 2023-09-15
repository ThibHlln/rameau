cdef class Optimization:
    cdef void *_ptr
    cdef bint _alloc
    @staticmethod
    cdef Optimization _no_alloc()

cdef extern from '':
    cdef void optimization_alloc(void *ptr)
    cdef void optimization_dealloc(void *ptr)
    cdef void optimization_get_starting_date(void *ptr, void *ptr1)
    cdef void optimization_set_starting_date(void *ptr, void *ptr1)
    cdef void optimization_set_default_starting_date(void *ptr)
    cdef void optimization_get_ending_date(void *ptr, void *ptr1)
    cdef void optimization_set_ending_date(void *ptr, void *ptr1)
    cdef void optimization_set_default_ending_date(void *ptr)
    cdef void optimization_get_transformation_size(void *ptr, int* d)
    cdef void optimization_get_transformation(void *ptr, void *ptr1, int* d)
    cdef void optimization_set_transformation(void *ptr, void *ptr1, int* d)
    cdef void optimization_get_selected_basins_size(void *ptr, int* d)
    cdef void optimization_get_selected_basins(void *ptr, void *ptr1, int* d)
    cdef void optimization_set_selected_basins(void *ptr, void *ptr1, int* d)
    cdef void optimization_get_objective_function_size(void *ptr, int* d)
    cdef void optimization_get_objective_function(void *ptr, void *ptr1, int* d)
    cdef void optimization_set_objective_function(void *ptr, void *ptr1, int* d)
    cdef void optimization_get_maxit(void *ptr, int *val)
    cdef void optimization_set_maxit(void *ptr, int *val)
    cdef void optimization_get_cycles(void *ptr, int *val)
    cdef void optimization_set_cycles(void *ptr, int *val)
    cdef void basin_get_name_size(void *ptr, int *d)
    cdef void basin_get_name(void *ptr, char *var, int *d)
    cdef void basin_set_name(void *ptr, char *var, int *d)