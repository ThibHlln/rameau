from pygardenia.wrappers.datetime_f cimport Datetime_f
cimport pygardenia.wrappers.optimization as wrapper
from pygardenia.wrappers.utils import _check_kwargs
import datetime
from libc.stdlib cimport malloc, free

cdef class Optimization:
    def __cinit__(self, **kwargs):
        alloc = kwargs.get("alloc", True)
        if alloc:
            wrapper.optimization_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False
        
    def __dealloc__(self):
        if self._destroy:
            wrapper.optimization_dealloc(&self._ptr)

    def __init__(
            self,
            maxit: int | float = 0,
            cycles: int | float = 0,
            starting_date: datetime.datetime = None,
            ending_date: datetime.datetime = None,
            method: str = "all",
            transformation: str = "no",
            objective_function: str = "nse",
            **kwargs
        ):

        _check_kwargs(
            kwargs,
            [
                "maxit", "cycles", "starting_date", "ending_date", 
                "transformation", "method", "objective_function"
            ]
        )

        alloc = kwargs.get("alloc", True)
        if alloc:
            self.maxit = int(maxit)
            self.cycles = int(cycles)
            self.starting_date = starting_date
            self.ending_date = ending_date

            if transformation not in ["no", "square root", "inverse", "fifth root", "log"]:
                raise ValueError("Incorrect value for transformation argument.")
            self.transformation = transformation.encode("utf-8")

            if method not in ["all", "strahler", "independent"]:
                raise ValueError("Incorrect value for method argument.")
            self.method = method.encode("utf-8")

            if objective_function not in ["nse", "kge", "kge_2012"]:
                raise ValueError("Incorrect value for objective_function argument.")
            self.objective_function = objective_function.encode("utf-8")

    @property
    def maxit(self):
        cdef int var
        wrapper.optimization_get_maxit(&self._ptr, &var)
        return var
        
    @maxit.setter
    def maxit(self, int var):
        wrapper.optimization_set_maxit(&self._ptr, &var)

    @property
    def starting_date(self):
        cdef void *ptr
        wrapper.optimization_get_starting_date(&self._ptr, &ptr)
        date = Datetime_f(alloc=False)
        date._ptr = ptr
        return date.getDatetime()
        
    @starting_date.setter
    def starting_date(self, date):
        if date is not None:
            date_f = Datetime_f()
            date_f.setDatetime(date)
            wrapper.optimization_set_starting_date(&self._ptr, &date_f._ptr)
        else:
            wrapper.optimization_set_default_starting_date(&self._ptr)

    @property
    def ending_date(self):
        cdef void *ptr
        wrapper.optimization_get_ending_date(&self._ptr, &ptr)
        date = Datetime_f(alloc=False)
        date._ptr = ptr
        return date.getDatetime()
        
    @ending_date.setter
    def ending_date(self, date):
        if date is not None:
            date_f = Datetime_f()
            date_f.setDatetime(date)
            wrapper.optimization_set_ending_date(&self._ptr, &date_f._ptr)
        else:
            wrapper.optimization_set_default_ending_date(&self._ptr)


    @property
    def cycles(self):
        cdef int val
        wrapper.optimization_get_cycles(&self._ptr, &val)
        return datetime.timedelta(seconds=val)
        
    @cycles.setter
    def cycles(self, int val):
        cdef int var
        wrapper.optimization_set_cycles(&self._ptr,  &var)

    @property
    def transformation(self):
        cdef int d
        wrapper.optimization_get_transformation_size(&self._ptr, &d)
        cdef char* var = <char *> malloc((d + 1) * sizeof(char))
        wrapper.optimization_get_transformation(&self._ptr, var, &d)
        cdef bytes py_string
        py_string = var
        free(var)
        return py_string.decode("utf-8")
    
    @transformation.setter
    def transformation(self, char *var):
        cdef int d = len(var)
        wrapper.optimization_set_transformation(&self._ptr, var, &d)

    @property
    def objective_function(self):
        cdef int d
        wrapper.optimization_get_objective_function_size(&self._ptr, &d)
        cdef char* var = <char *> malloc((d + 1) * sizeof(char))
        wrapper.optimization_get_objective_function(&self._ptr, var, &d)
        cdef bytes py_string
        py_string = var
        free(var)
        return py_string.decode("utf-8")
    
    @objective_function.setter
    def objective_function(self, char *var):
        cdef int d = len(var)
        wrapper.optimization_set_objective_function(&self._ptr, var, &d)

    @property
    def method(self):
        cdef int d
        wrapper.optimization_get_selected_basins_size(&self._ptr, &d)
        cdef char* var = <char *> malloc((d + 1) * sizeof(char))
        wrapper.optimization_get_selected_basins(&self._ptr, var, &d)
        cdef bytes py_string
        py_string = var
        free(var)
        return py_string.decode("utf-8")
    
    @method.setter
    def method(self, char *var):
        cdef int d = len(var)
        wrapper.optimization_set_selected_basins(&self._ptr, var, &d)