cdef class InputControl:
    cdef void *_ptr
    cdef bint _alloc 
    @staticmethod
    cdef InputControl _no_alloc()

cdef extern from '':
    cdef void input_control_alloc(void *ptr)
    cdef void input_control_dealloc(void *ptr)
    cdef void input_control_get_nbasin(void *ptr, int *val)
    cdef void input_control_set_nbasin(void *ptr, int *val)
    cdef void input_control_get_rainfall(void *ptr, void *ptr1)
    cdef void input_control_set_rainfall(void *ptr, void *ptr1)
    cdef void input_control_get_pet(void *ptr, void *ptr1)
    cdef void input_control_set_pet(void *ptr, void *ptr1)
    cdef void input_control_get_snow(void *ptr, void *ptr1)
    cdef void input_control_set_snow(void *ptr, void *ptr1)
    cdef void input_control_get_temperature(void *ptr, void *ptr1)
    cdef void input_control_set_temperature(void *ptr, void *ptr1)
    cdef void input_control_get_riverobs(void *ptr, void *ptr1)
    cdef void input_control_set_riverobs(void *ptr, void *ptr1)
    cdef void input_control_get_riverpumping(void *ptr, void *ptr1)
    cdef void input_control_set_riverpumping(void *ptr, void *ptr1)
    cdef void input_control_get_groundwaterobs(void *ptr, void *ptr1)
    cdef void input_control_set_groundwaterobs(void *ptr, void *ptr1)
    cdef void input_control_get_groundwaterpumping(void *ptr, void *ptr1)
    cdef void input_control_set_groundwaterpumping(void *ptr, void *ptr1)
    cdef void input_control_check_timesteps(void *ptr, void *ptr1)
    cdef void input_control_allocate_all_meteo_inputs(void *ptr)