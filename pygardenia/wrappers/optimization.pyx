from pygardenia.wrappers.datetime_f cimport Datetime_f
cimport pygardenia.wrappers.optimization as wrapper
from libc.stdlib cimport malloc, free
from pygardenia.wrappers._utils import _check_literal, _check_datetime
import datetime

cdef class Optimization:
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.optimization_alloc(&self._ptr)
        
    def __dealloc__(self):
        if self._alloc:
            wrapper.optimization_dealloc(&self._ptr)

    def __init__(
            self,
            maxit=0,
            cycles=0,
            starting_date=None,
            ending_date=None,
            method="all",
            transformation=None,
            objective_function="nse",
        ):

        self.maxit = int(maxit)
        self.cycles = int(cycles)

        if starting_date is not None:
            _check_datetime(starting_date)
            self.starting_date = starting_date
        else:
            wrapper.optimization_set_default_starting_date(&self._ptr)

        if ending_date is not None:
            _check_datetime(ending_date)
            self.ending_date = ending_date
        else:
            wrapper.optimization_set_default_ending_date(&self._ptr)
        
        if transformation is None:
            transformation = "no"
        _check_literal(
            transformation, ["no", "square root", "inverse", "fifth root", "log"]
        )
        self.transformation = transformation.encode("utf-8")

        _check_literal(
            method, ["all", "strahler", "independent"]
        )
        self.method = method.encode("utf-8")

        _check_literal(
            objective_function, ["nse", "kge", "kge_2012"]
        )
        self.objective_function = objective_function.encode("utf-8")

    def __eq__(self, Optimization other):
        return (
            self.maxit == other.maxit and
            self.cycles == other.cycles and
            self.starting_date == other.starting_date and
            self.ending_date == other.ending_date and
            self.method == other.method and
            self.transformation == other.transformation and
            self.objective_function == other.objective_function
        )

    @staticmethod
    cdef Optimization _no_alloc():
        cdef Optimization wrapper = Optimization.__new__(Optimization, _alloc=False)
        return wrapper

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
        date = Datetime_f._no_alloc()
        wrapper.optimization_get_starting_date(&self._ptr, &date._ptr)
        return date.getDatetime()
        
    @starting_date.setter
    def starting_date(self, date):
        date_f = Datetime_f()
        date_f.setDatetime(date)
        wrapper.optimization_set_starting_date(&self._ptr, &date_f._ptr)

    @property
    def ending_date(self):
        date = Datetime_f._no_alloc()
        wrapper.optimization_get_ending_date(&self._ptr, &date._ptr)
        return date.getDatetime()
        
    @ending_date.setter
    def ending_date(self, date):
        date_f = Datetime_f()
        date_f.setDatetime(date)
        wrapper.optimization_set_ending_date(&self._ptr, &date_f._ptr)

    @property
    def cycles(self):
        cdef int val
        wrapper.optimization_get_cycles(&self._ptr, &val)
        return val
        
    @cycles.setter
    def cycles(self, int val):
        wrapper.optimization_set_cycles(&self._ptr,  &val)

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