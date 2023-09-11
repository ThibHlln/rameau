from pygardenia.wrappers.datetime_f cimport Datetime_f
cimport pygardenia.wrappers.forecast as wrapper
from pygardenia.wrappers.utils import _check_kwargs
import datetime
from libc.stdlib cimport malloc, free

cdef class Forecast:
    def __cinit__(self, **kwargs):
        alloc = kwargs.get("alloc", True)
        if alloc:
            wrapper.forecast_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False
        
    def __dealloc__(self):
        if self._destroy:
            wrapper.forecast_dealloc(&self._ptr)

    def __init__(
            self,
            emission_date: datetime.datetime = None,
            scope: datetime.timedelta = datetime.timedelta(1),
            **kwargs
        ):

        _check_kwargs(
            kwargs,
            [
                "emission_date", "scope"
            ]
        )


        alloc = kwargs.get("alloc", True)
        if alloc:
            self.emission_date = emission_date
            self.scope = scope

    @property
    def emission_date(self):
        cdef void *ptr
        wrapper.forecast_get_emission_date(&self._ptr, &ptr)
        date = Datetime_f(alloc=False)
        date._ptr = ptr
        return date.getDatetime()
        
    @emission_date.setter
    def emission_date(self, date):
        if date is not None:
            date_f = Datetime_f()
            date_f.setDatetime(date)
            wrapper.forecast_set_emission_date(&self._ptr, &date_f._ptr)
        else:
            wrapper.forecast_set_default_emission_date(&self._ptr)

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