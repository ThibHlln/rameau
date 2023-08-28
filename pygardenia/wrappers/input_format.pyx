from pygardenia.wrappers.datetime_f cimport Datetime_f
import datetime

cdef class InputFormat:
    def __cinit__(self, bint alloc=True, **kwargs):
        if alloc:
            input_format_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False
        self.meteo_files = kwargs.get("meteo_files", False)
        self.starting_date = kwargs.get(
            "starting_date",
            datetime.datetime(1900, 1, 1)
        )
        self.tstep = kwargs.get(
            "timestep",
            datetime.timedelta(days=1)
        )
        
    def __dealloc__(self):
        if self._destroy:
            input_format_dealloc(&self._ptr)

    @property
    def meteo_files(self):
        cdef bint var
        input_format_get_meteo_files(&self._ptr, &var)
        return var
        
    @meteo_files.setter
    def meteo_files(self, bint var):
        input_format_set_meteo_files(&self._ptr, &var)

    @property
    def starting_date(self):
        cdef void *ptr
        cdef Datetime_f date
        input_format_get_starting_date(&self._ptr, &ptr)
        date = Datetime_f(alloc=False)
        date._ptr = ptr
        return date.getDatetime()
        
    @starting_date.setter
    def starting_date(self, date):
        cdef Datetime_f date_f
        date_f = Datetime_f()
        date_f.setDatetime(date)
        input_format_set_starting_date(&self._ptr, &date_f._ptr)

    @property
    def tstep(self):
        cdef int val
        input_format_get_tstep(&self._ptr, &val)
        return datetime.timedelta(seconds=val)
        
    @tstep.setter
    def tstep(self, val):
        cdef int var
        var = int(val.total_seconds())
        input_format_set_tstep(&self._ptr,  &var)