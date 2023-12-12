from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
cdef class Tree(_BaseWrapperClass):
    @staticmethod
    cdef Tree _no_alloc()
    cdef list id_basin
    cdef list name_basin

cdef extern from '':
    cdef void tree_alloc(void *ptr)
    cdef void tree_dealloc(void *ptr)
    cdef void tree_get_basins_size(void *ptr, int* d, bint* alloc)
    cdef void tree_get_basins(void *ptr, void *ptr1, int* d)
    cdef void tree_set_basins(void *ptr, void *ptr1, int *d)
    cdef void tree_get_nbasin(void *ptr, int *d)
    cdef void tree_set_nbasin(void *ptr, int *d)
    cdef void tree_get_nconfl(void *ptr, int *d)
    cdef void tree_set_nconfl(void *ptr, int *d)
    cdef void tree_get_ngw_reservoir(void *ptr, int *d)
    cdef void tree_set_ngw_reservoir(void *ptr, int *d)
    cdef void tree_sub_set_nconfl(void *ptr)
    cdef void tree_sub_set_ngw_reservoir(void *ptr)
    cdef void tree_sub_set_strahler_order(void *ptr)
    cdef void tree_sub_set_meteo(void *ptr)
    cdef void tree_sub_set_obslim(void *ptr)
    cdef void tree_read_tree_from_file(void *ptr, char *var, int *len1)