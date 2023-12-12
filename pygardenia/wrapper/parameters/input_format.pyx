import datetime

from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
from pygardenia.wrappers.datetime_f cimport Datetime_f
cimport pygardenia.wrappers.parameters.input_format as wrapper
from pygardenia.wrappers._utils import (
    _check_bool, _check_datetime, _check_timedelta
)

cdef class InputFormat(_BaseWrapperClass):
    __slots__ = ("meteo_files", "starting_date", "tstep")
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.input_format_alloc(&self._ptr)
        
    def __dealloc__(self):
        if self._alloc:
            wrapper.input_format_dealloc(&self._ptr)
    
    def __init__(
        self,
        meteo_files=False,
        starting_date=datetime.datetime(1900, 1, 1),
        tstep=datetime.timedelta(days=1),
        ):
        _check_bool(meteo_files)
        self.meteo_files = meteo_files
        if starting_date is not None:
            _check_datetime(starting_date)
            self.starting_date = starting_date
        _check_timedelta(tstep)
        self.tstep = tstep

    @staticmethod
    cdef InputFormat _no_alloc():
        cdef InputFormat wrapper = InputFormat.__new__(InputFormat, _alloc=False)
        return wrapper

    @property
    def meteo_files(self):
        cdef bint var
        wrapper.input_format_get_meteo_files(&self._ptr, &var)
        return var
        
    @meteo_files.setter
    def meteo_files(self, bint var):
        wrapper.input_format_set_meteo_files(&self._ptr, &var)

    @property
    def starting_date(self):
        date = Datetime_f._no_alloc()
        wrapper.input_format_get_starting_date(&self._ptr, &date._ptr)
        if date._ptr:
            return date.getDatetime()
        
    @starting_date.setter
    def starting_date(self, date):
        if date is not None:
            date_f = Datetime_f()
            date_f.setDatetime(date)
            wrapper.input_format_set_starting_date(&self._ptr, &date_f._ptr)

    @property
    def tstep(self):
        cdef int val
        wrapper.input_format_get_tstep(&self._ptr, &val)
        return datetime.timedelta(seconds=val)
        
    @tstep.setter
    def tstep(self, val):
        cdef int var
        var = int(val.total_seconds())
        wrapper.input_format_set_tstep(&self._ptr,  &var)