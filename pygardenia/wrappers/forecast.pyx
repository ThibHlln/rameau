from pygardenia.wrappers.datetime_f cimport Datetime_f
from pygardenia.wrappers.input_format cimport InputFormat
from pygardenia.wrappers.input_control cimport InputControl
from pygardenia.wrappers.files cimport Files
from pygardenia.wrappers._utils import(
    _check_datetime, _check_timedelta, _construct_type
)
cimport pygardenia.wrappers.forecast as wrapper
import datetime
import pygardenia as pg
import numpy as np
cimport numpy as np
from numpy cimport ndarray

cdef class Forecast:
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.forecast_alloc(&self._ptr)
        
    def __dealloc__(self):
        if self._alloc:
            wrapper.forecast_dealloc(&self._ptr)

    def __init__(
        self,
        emission_date=None,
        scope=datetime.timedelta(1),
        input_control=None,
        year_members=None
        ):

        if emission_date is not None:
            _check_datetime(emission_date)
            self.emission_date = emission_date
        else:
            wrapper.forecast_set_default_emission_date(&self._ptr)

        _check_timedelta(scope)
        self.scope = scope

        if input_control is not None:
            self.input_control = _construct_type(input_control, InputControl)
            self.input_format = self.input_control.input_format
            self.files = self.input_control.files
        else:
            self.input_control = None
            self.input_format = pg.InputFormat()
            self.files = pg.Files()
        
        if year_members is not None:
            if isinstance(year_members, list):
                self.year_members = np.array(year_members).astype(np.int32)
            elif isinstance(year_members, np.ndarray):
                self.year_members = year_members.astype(np.int32)
            else:
                raise TypeError(f"Type {type(year_members)} not allowed.")
        
    def __eq__(self, Forecast other):
        return (
            self.emission_date == other.emission_date and
            self.scope == other.scope and
            self.input_control == other.input_control and
            (self.year_members == other.year_members).all()
        )

    @staticmethod
    cdef Forecast _no_alloc():
        cdef Forecast wrapper = Forecast.__new__(Forecast, _alloc=False)
        return wrapper

    @property
    def emission_date(self):
        date = Datetime_f._no_alloc()
        wrapper.forecast_get_emission_date(&self._ptr, &date._ptr)
        return date.getDatetime()
        
    @emission_date.setter
    def emission_date(self, date):
        date_f = Datetime_f()
        date_f.setDatetime(date)
        wrapper.forecast_set_emission_date(&self._ptr, &date_f._ptr)

    @property
    def scope(self):
        cdef int val
        wrapper.forecast_get_scope(&self._ptr, &val)
        return datetime.timedelta(seconds=val)
        
    @scope.setter
    def scope(self, val):
        cdef int var
        var = int(val.total_seconds())
        wrapper.forecast_set_scope(&self._ptr,  &var)

    @property
    def input_format(self):
        val = InputFormat._no_alloc()
        wrapper.forecast_get_input_format(&self._ptr, &val._ptr)
        return val
        
    @input_format.setter
    def input_format(self, InputFormat val):
        wrapper.forecast_set_input_format(&self._ptr, &val._ptr)

    @property
    def files(self):
        val = Files._no_alloc()
        wrapper.forecast_get_files(&self._ptr, &val._ptr)
        return val
        
    @files.setter
    def files(self, Files val):
        wrapper.forecast_set_files(&self._ptr, &val._ptr)
    
    @property
    def year_members(self):
        cdef int d
        cdef bint alloc
        wrapper.forecast_get_year_members_size(&self._ptr, &d, &alloc)
        cdef ndarray var = np.empty((d, ), dtype=np.int32)
        if alloc:
            wrapper.forecast_get_year_members(&self._ptr, <int *>var.data, &d)
            return np.array(var).astype(int)
        else:
            return None

    @year_members.setter
    def year_members(self, ndarray[int, ndim=1] val):
        cdef int d
        d = val.shape[0]
        wrapper.forecast_set_year_members(&self._ptr, <int *> val.data, &d)