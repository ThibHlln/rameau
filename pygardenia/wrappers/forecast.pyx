from pygardenia.wrappers.datetime_f cimport Datetime_f
import datetime
from libc.stdlib cimport malloc, free

cdef class Forecast:
    def __cinit__(self, bint alloc=True, **kwargs):
        if alloc:
            forecast_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False
        
    def __dealloc__(self):
        if self._destroy:
            forecast_dealloc(&self._ptr)

    @property
    def emission_date(self):
        cdef void *ptr
        forecast_get_emission_date(&self._ptr, &ptr)
        date = Datetime_f(alloc=False)
        date._ptr = ptr
        return date.getDatetime()
        
    @emission_date.setter
    def emission_date(self, date):
        if date is not None:
            date_f = Datetime_f()
            date_f.setDatetime(date)
            forecast_set_emission_date(&self._ptr, &date_f._ptr)
        else:
            forecast_set_default_emission_date(&self._ptr)

    @property
    def scope(self):
        cdef int val
        forecast_get_scope(&self._ptr, &val)
        return datetime.timedelta(seconds=val)
        
    @scope.setter
    def scope(self, val):
        cdef int var
        var = int(val.total_seconds())
        forecast_set_scope(&self._ptr,  &var)