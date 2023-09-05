from pygardenia.wrappers.datetime_f cimport Datetime_f
import datetime
from libc.stdlib cimport malloc, free

cdef class Optimization:
    def __cinit__(self, bint alloc=True, **kwargs):
        if alloc:
            optimization_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False
        
    def __dealloc__(self):
        if self._destroy:
            optimization_dealloc(&self._ptr)

    @property
    def maxit(self):
        cdef int var
        optimization_get_maxit(&self._ptr, &var)
        return var
        
    @maxit.setter
    def maxit(self, int var):
        optimization_set_maxit(&self._ptr, &var)

    @property
    def starting_date(self):
        cdef void *ptr
        optimization_get_starting_date(&self._ptr, &ptr)
        date = Datetime_f(alloc=False)
        date._ptr = ptr
        return date.getDatetime()
        
    @starting_date.setter
    def starting_date(self, date):
        if date is not None:
            date_f = Datetime_f()
            date_f.setDatetime(date)
            optimization_set_starting_date(&self._ptr, &date_f._ptr)
        else:
            optimization_set_default_starting_date(&self._ptr)

    @property
    def ending_date(self):
        cdef void *ptr
        optimization_get_ending_date(&self._ptr, &ptr)
        date = Datetime_f(alloc=False)
        date._ptr = ptr
        return date.getDatetime()
        
    @ending_date.setter
    def ending_date(self, date):
        if date is not None:
            date_f = Datetime_f()
            date_f.setDatetime(date)
            optimization_set_ending_date(&self._ptr, &date_f._ptr)
        else:
            optimization_set_default_ending_date(&self._ptr)


    @property
    def cycles(self):
        cdef int val
        optimization_get_cycles(&self._ptr, &val)
        return datetime.timedelta(seconds=val)
        
    @cycles.setter
    def cycles(self, int val):
        cdef int var
        optimization_set_cycles(&self._ptr,  &var)

    @property
    def transformation(self):
        cdef int d
        optimization_get_transformation_size(&self._ptr, &d)
        cdef char* var = <char *> malloc((d + 1) * sizeof(char))
        optimization_get_transformation(&self._ptr, var, &d)
        cdef bytes py_string
        py_string = var
        free(var)
        return py_string.decode("utf-8")
    
    @transformation.setter
    def transformation(self, char *var):
        cdef int d = len(var)
        optimization_set_transformation(&self._ptr, var, &d)

    @property
    def objective_function(self):
        cdef int d
        optimization_get_objective_function_size(&self._ptr, &d)
        cdef char* var = <char *> malloc((d + 1) * sizeof(char))
        optimization_get_objective_function(&self._ptr, var, &d)
        cdef bytes py_string
        py_string = var
        free(var)
        return py_string.decode("utf-8")
    
    @objective_function.setter
    def objective_function(self, char *var):
        cdef int d = len(var)
        optimization_set_objective_function(&self._ptr, var, &d)

    @property
    def method(self):
        cdef int d
        optimization_get_selected_basins_size(&self._ptr, &d)
        cdef char* var = <char *> malloc((d + 1) * sizeof(char))
        optimization_get_selected_basins(&self._ptr, var, &d)
        cdef bytes py_string
        py_string = var
        free(var)
        return py_string.decode("utf-8")
    
    @method.setter
    def method(self, char *var):
        cdef int d = len(var)
        optimization_set_selected_basins(&self._ptr, var, &d)