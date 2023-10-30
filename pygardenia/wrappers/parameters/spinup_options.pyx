from libc.stdlib cimport malloc, free

from pygardenia.wrappers.datetime_f cimport Datetime_f
cimport pygardenia.wrappers.parameters.spinup_options as wrapper
from pygardenia.wrappers._utils import _check_literal, _check_datetime

cdef class SpinupOptions(BaseWrapperClass):
    __slots__ = (
        "cycles", "starting_date", "ending_date"
    )
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.spinup_options_alloc(&self._ptr)
        
    def __dealloc__(self):
        if self._alloc:
            wrapper.spinup_options_dealloc(&self._ptr)

    def __init__(
            self,
            cycles=0,
            starting_date=None,
            ending_date=None,
        ):

        self.cycles = int(cycles)

        if starting_date is not None:
            _check_datetime(starting_date)
            self.starting_date = starting_date
        else:
            wrapper.spinup_options_set_default_starting_date(&self._ptr)

        if ending_date is not None:
            _check_datetime(ending_date)
            self.ending_date = ending_date
        else:
            wrapper.spinup_options_set_default_ending_date(&self._ptr)

    @staticmethod
    cdef SpinupOptions _no_alloc():
        cdef SpinupOptions wrapper = SpinupOptions.__new__(SpinupOptions, _alloc=False)
        return wrapper

    @property
    def starting_date(self):
        date = Datetime_f._no_alloc()
        wrapper.spinup_options_get_starting_date(&self._ptr, &date._ptr)
        return date.getDatetime()
        
    @starting_date.setter
    def starting_date(self, date):
        date_f = Datetime_f()
        date_f.setDatetime(date)
        wrapper.spinup_options_set_starting_date(&self._ptr, &date_f._ptr)

    @property
    def ending_date(self):
        date = Datetime_f._no_alloc()
        wrapper.spinup_options_get_ending_date(&self._ptr, &date._ptr)
        return date.getDatetime()
        
    @ending_date.setter
    def ending_date(self, date):
        date_f = Datetime_f()
        date_f.setDatetime(date)
        wrapper.spinup_options_set_ending_date(&self._ptr, &date_f._ptr)

    @property
    def cycles(self):
        cdef int val
        wrapper.spinup_options_get_cycles(&self._ptr, &val)
        return val
        
    @cycles.setter
    def cycles(self, int val):
        wrapper.spinup_options_set_cycles(&self._ptr,  &val)