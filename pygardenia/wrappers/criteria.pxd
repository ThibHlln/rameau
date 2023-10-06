from pygardenia.wrappers._base_wrapper_class cimport BaseWrapperClass
cdef class CriteriaGroundwater(BaseWrapperClass):
    @staticmethod
    cdef CriteriaGroundwater _no_alloc()

cdef class CriteriaRiverflow(BaseWrapperClass):
    @staticmethod
    cdef CriteriaRiverflow _no_alloc()

cdef extern from '':
    cdef void criteria_groundwater_alloc(void *ptr)
    cdef void criteria_groundwater_dealloc(void *ptr)
    cdef void criteria_groundwater_get_nash(void *ptr, float *val)
    cdef void criteria_groundwater_set_nash(void *ptr, float *val)
    cdef void criteria_riverflow_alloc(void *ptr)
    cdef void criteria_riverflow_dealloc(void *ptr)
    cdef void criteria_riverflow_get_nash(void *ptr, float *val)
    cdef void criteria_riverflow_set_nash(void *ptr, float *val)
    cdef void criteria_riverflow_get_kge(void *ptr, float *val)
    cdef void criteria_riverflow_set_kge(void *ptr, float *val)
    cdef void criteria_riverflow_get_kge_2012(void *ptr, float *val)
    cdef void criteria_riverflow_set_kge_2012(void *ptr, float *val)
    cdef void criteria_riverflow_get_nash_sqrt(void *ptr, float *val)
    cdef void criteria_riverflow_set_nash_sqrt(void *ptr, float *val)
    cdef void criteria_riverflow_get_kge_sqrt(void *ptr, float *val)
    cdef void criteria_riverflow_set_kge_sqrt(void *ptr, float *val)
    cdef void criteria_riverflow_get_kge_2012_sqrt(void *ptr, float *val)
    cdef void criteria_riverflow_set_kge_2012_sqrt(void *ptr, float *val)
    cdef void criteria_riverflow_get_nash_log(void *ptr, float *val)
    cdef void criteria_riverflow_set_nash_log(void *ptr, float *val)
    cdef void criteria_riverflow_get_kge_log(void *ptr, float *val)
    cdef void criteria_riverflow_set_kge_log(void *ptr, float *val)
    cdef void criteria_riverflow_get_kge_2012_log(void *ptr, float *val)
    cdef void criteria_riverflow_set_kge_2012_log(void *ptr, float *val)
    cdef void criteria_riverflow_get_ratio(void *ptr, float *val)
    cdef void criteria_riverflow_set_ratio(void *ptr, float *val)
