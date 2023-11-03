import datetime
import numpy as np
cimport numpy as np
from numpy cimport ndarray
from libc.stdlib cimport malloc, free

import pygardenia as pg

from pygardenia.wrappers._base_wrapper_class cimport BaseWrapperClass
from pygardenia.wrappers.datetime_f cimport Datetime_f
from pygardenia.wrappers.parameters.input_format cimport InputFormat
from pygardenia.wrappers.io.input_control cimport InputControl
from pygardenia.wrappers.parameters.files cimport Files
from pygardenia.wrappers._utils import(
    _check_literal, _check_datetime, _check_timedelta,
    _check_bool, _build_type
)
cimport pygardenia.wrappers.parameters.forecast_options as wrapper

cdef class ForecastOptions(BaseWrapperClass):
    __slots__ = (
        "emission_date", "scope",
        "input_control", "year_members",
        "correction", "pumping_date", 
        "quantiles_output", "quantiles",
        "norain"
    )
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.forecast_options_alloc(&self._ptr)
        
    def __dealloc__(self):
        if self._alloc:
            wrapper.forecast_options_dealloc(&self._ptr)

    def __init__(
        self,
        emission_date=None,
        scope=datetime.timedelta(1),
        input_control=None,
        year_members=None,
        correction=None,
        pumping_date=None,
        quantiles_output=False,
        quantiles=np.array([10, 20, 50, 80, 90]),
        norain=False
    ):
        if emission_date is not None:
            _check_datetime(emission_date)
            self.emission_date = emission_date
        else:
            wrapper.forecast_options_set_default_emission_date(&self._ptr)

        if pumping_date is not None:
            _check_datetime(pumping_date)
            self.pumping_date = pumping_date
        else:
            wrapper.forecast_options_set_default_pumping_date(&self._ptr)

        _check_timedelta(scope)
        self.scope = scope

        if correction is None:
            correction = "no"
        _check_literal(
            correction, ["no", "halflife"]
        )
        self.correction = correction

        if input_control is not None:
            self.input_control = _build_type(input_control, InputControl)
        else:
            self.input_control = InputControl()

        if year_members is not None:
            if isinstance(year_members, list):
                self.year_members = np.array(year_members).astype(np.int32)
            elif isinstance(year_members, np.ndarray):
                self.year_members = year_members.astype(np.int32)
            else:
                raise TypeError(f"Type {type(year_members)} not allowed.")

        _check_bool(quantiles_output)
        self.quantiles_output = quantiles_output

        if isinstance(quantiles, list):
            self.quantiles = np.array(quantiles).astype(np.int32)
        elif isinstance(quantiles, np.ndarray):
            self.quantiles = quantiles.astype(np.int32)
        else:
            raise TypeError(f"Type {type(quantiles)} not allowed.")
        
        _check_bool(norain)
        self.norain = norain
        
    def __eq__(self, ForecastOptions other):
        return super().__eq__(other)

    @staticmethod
    cdef ForecastOptions _no_alloc():
        cdef ForecastOptions wrapper = ForecastOptions.__new__(ForecastOptions, _alloc=False)
        return wrapper

    @property
    def emission_date(self):
        date = Datetime_f._no_alloc()
        wrapper.forecast_options_get_emission_date(&self._ptr, &date._ptr)
        return date.getDatetime()
        
    @emission_date.setter
    def emission_date(self, date):
        date_f = Datetime_f()
        date_f.setDatetime(date)
        wrapper.forecast_options_set_emission_date(&self._ptr, &date_f._ptr)

    @property
    def pumping_date(self):
        date = Datetime_f._no_alloc()
        wrapper.forecast_options_get_pumping_date(&self._ptr, &date._ptr)
        return date.getDatetime()
        
    @pumping_date.setter
    def pumping_date(self, date):
        date_f = Datetime_f()
        date_f.setDatetime(date)
        wrapper.forecast_options_set_pumping_date(&self._ptr, &date_f._ptr)

    @property
    def scope(self):
        cdef int val
        wrapper.forecast_options_get_scope(&self._ptr, &val)
        return datetime.timedelta(seconds=val)
        
    @scope.setter
    def scope(self, val):
        cdef int var
        var = int(val.total_seconds())
        wrapper.forecast_options_set_scope(&self._ptr,  &var)

    @property
    def input_control(self):
        val = InputControl._no_alloc()
        wrapper.forecast_options_get_input_control(&self._ptr, &val._ptr)
        return val
        
    @input_control.setter
    def input_control(self, InputControl val):
        wrapper.forecast_options_set_input_control(&self._ptr, &val._ptr)

    @property
    def year_members(self):
        cdef int d
        cdef bint alloc
        wrapper.forecast_options_get_year_members_size(&self._ptr, &d, &alloc)
        cdef ndarray var = np.empty((d, ), dtype=np.int32)
        if alloc:
            wrapper.forecast_options_get_year_members(&self._ptr, <int *>var.data, &d)
        return np.array(var)

    @year_members.setter
    def year_members(self, ndarray[int, ndim=1] val):
        cdef int d
        d = val.shape[0]
        if d > 0:
            wrapper.forecast_options_set_year_members(&self._ptr, <int *> val.data, &d)

    @property
    def quantiles_output(self):
        cdef bint val
        wrapper.forecast_options_get_quantiles_output(&self._ptr, &val)
        return val
        
    @quantiles_output.setter
    def quantiles_output(self, bint val):
        wrapper.forecast_options_set_quantiles_output(&self._ptr, &val)

    @property
    def quantiles(self):
        cdef int d
        cdef bint alloc
        wrapper.forecast_options_get_quantiles_size(&self._ptr, &d, &alloc)
        cdef ndarray var = np.empty((d, ), dtype=np.int32)
        if alloc:
            wrapper.forecast_options_get_quantiles(&self._ptr, <int *>var.data, &d)
        return np.array(var)

    @quantiles.setter
    def quantiles(self, ndarray[int, ndim=1] val):
        cdef int d
        d = val.shape[0]
        if d > 0:
            wrapper.forecast_options_set_quantiles(&self._ptr, <int *> val.data, &d)

    @property
    def correction(self):
        cdef int d
        wrapper.forecast_options_get_correction_size(&self._ptr, &d)
        cdef char* var = <char *> malloc((d + 1) * sizeof(char))
        wrapper.forecast_options_get_correction(&self._ptr, var, &d)
        cdef bytes py_string
        py_string = var
        free(var)
        return py_string.decode("utf-8")
    
    @correction.setter
    def correction(self, str var):
        bvar = var.encode("utf-8")
        cdef char* cvar
        cvar = bvar
        cdef int d = len(cvar)
        wrapper.forecast_options_set_correction(&self._ptr, cvar, &d)

    @property
    def norain(self):
        cdef bint val
        wrapper.forecast_options_get_norain(&self._ptr, &val)
        return val
        
    @norain.setter
    def norain(self, bint val):
        wrapper.forecast_options_set_norain(&self._ptr, &val)
