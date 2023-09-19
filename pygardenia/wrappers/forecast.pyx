from pygardenia.wrappers.datetime_f cimport Datetime_f
from pygardenia.wrappers._utils import _check_datetime, _check_timedelta
cimport pygardenia.wrappers.forecast as wrapper
import datetime

cdef class Forecast:
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.forecast_alloc(&self._ptr)
        
    def __dealloc__(self):
        if self._alloc:
            wrapper.forecast_dealloc(&self._ptr)

    def __init__(self, emission_date=None, scope=datetime.timedelta(1)):
        if emission_date is not None:
            _check_datetime(emission_date)
            self.emission_date = emission_date
        else:
            wrapper.forecast_set_default_emission_date(&self._ptr)
        _check_timedelta(scope)
        self.scope = scope
    
    def __eq__(self, Forecast other):
        return (
            self.emission_date == other.emission_date and
            self.scope == other.scope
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