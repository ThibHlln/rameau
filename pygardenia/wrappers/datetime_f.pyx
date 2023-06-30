import datetime

cdef class Datetime_f:
    def __cinit__(self, bint alloc = True):
        if alloc:
            datetime_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False

    def __dealloc__(self):
        if self._destroy:
            datetime_dealloc(&self._ptr)
    
    def getDatetime(self):
        cdef int year
        cdef int month
        cdef int day
        cdef int hour
        cdef int minute
        cdef int second
        cdef int millisecond
        cdef double tz
        datetime_get_datetime(&self._ptr, &year, &month, &day, &hour, &minute, &second, &millisecond, &tz)
        date = datetime.datetime(year=year, day=day, month=month,
            hour=hour, minute=minute, second=second,
            microsecond=millisecond*1000
        )
        return date
