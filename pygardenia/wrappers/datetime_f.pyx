import datetime
import warnings
cimport pygardenia.wrappers.datetime_f as wrapper

cdef class Datetime_f:
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.datetime_alloc(&self._ptr)

    def __dealloc__(self):
        if self._alloc:
            wrapper.datetime_dealloc(&self._ptr)

    @staticmethod
    cdef Datetime_f _no_alloc():
        cdef Datetime_f wrapper = Datetime_f.__new__(Datetime_f, _alloc=False)
        return wrapper
    
    def getDatetime(self):
        cdef int year
        cdef int month
        cdef int day
        cdef int hour
        cdef int minute
        cdef int second
        cdef int millisecond

        wrapper.datetime_get_datetime(
            &self._ptr, &year, &month, &day,
            &hour, &minute, &second, &millisecond
        )
        if 0 < year <= 9999:
            date = datetime.datetime(year=year, day=day, month=month,
                hour=hour, minute=minute, second=second,
                microsecond=millisecond*1000
            )
            return date
        else:
            warnings.warn("Incompatibility between fortran and python datetime", RuntimeWarning)
            return None
    
    def setDatetime(self, date):
        cdef int year
        cdef int month
        cdef int day
        cdef int hour
        cdef int minute
        cdef int second
        cdef int millisecond

        year = date.year
        month = date.month
        day = date.day
        hour = date.hour
        minute = date.minute
        second = date.second
        millisecond = int(date.microsecond / 1000)
        datetime_set_datetime(
            &self._ptr, &year, &month, &day,
            &hour, &minute, &second, &millisecond
        )
