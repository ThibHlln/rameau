from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
cdef class OptimizationOptions(_BaseWrapperClass):
    @staticmethod
    cdef OptimizationOptions _no_alloc()

cdef extern from '':
    cdef void optimization_options_alloc(void *ptr)
    cdef void optimization_options_dealloc(void *ptr)
    cdef void optimization_options_get_starting_date(void *ptr, void *ptr1)
    cdef void optimization_options_set_starting_date(void *ptr, void *ptr1)
    cdef void optimization_options_get_ending_date(void *ptr, void *ptr1)
    cdef void optimization_options_set_ending_date(void *ptr, void *ptr1)
    cdef void optimization_options_get_transformation_size(void *ptr, int* d)
    cdef void optimization_options_get_transformation(void *ptr, void *ptr1, int* d)
    cdef void optimization_options_set_transformation(void *ptr, void *ptr1, int* d)
    cdef void optimization_options_get_method_size(void *ptr, int* d)
    cdef void optimization_options_get_method(void *ptr, void *ptr1, int* d)
    cdef void optimization_options_set_method(void *ptr, void *ptr1, int* d)
    cdef void optimization_options_get_objective_function_size(void *ptr, int* d)
    cdef void optimization_options_get_objective_function(void *ptr, void *ptr1, int* d)
    cdef void optimization_options_set_objective_function(void *ptr, void *ptr1, int* d)
    cdef void optimization_options_get_maxit(void *ptr, int *val)
    cdef void optimization_options_set_maxit(void *ptr, int *val)
    cdef void optimization_options_get_selected_basins_size(void *ptr, int *d, bint *alloc)
    cdef void optimization_options_get_selected_basins(void *ptr, int *val, int *d)
    cdef void optimization_options_set_selected_basins(void *ptr, int *val, int *d)