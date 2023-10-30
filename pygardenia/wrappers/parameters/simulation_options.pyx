from libc.stdlib cimport malloc, free

from pygardenia.wrappers.datetime_f cimport Datetime_f
from pygardenia.wrappers.parameters.spinup_options cimport SpinupOptions
cimport pygardenia.wrappers.parameters.simulation_options as wrapper
from pygardenia.wrappers._utils import _check_datetime, _check_str, _build_type

cdef class SimulationOptions(BaseWrapperClass):
    __slots__ = (
        "name", "starting_date", "spinup_options"
    )
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.simulation_options_alloc(&self._ptr)
        
    def __dealloc__(self):
        if self._alloc:
            wrapper.simulation_options_dealloc(&self._ptr)

    def __init__(
            self,
            name="simulation",
            starting_date=None,
            spinup_options=None,
        ):

        _check_str(name)
        self.name = name

        if starting_date is not None:
            _check_datetime(starting_date)
            self.starting_date = starting_date
        else:
            wrapper.simulation_options_set_default_starting_date(&self._ptr)
        
        if spinup_options is not None:
            self.spinup_options = _build_type(spinup_options, SpinupOptions)
        else:
            self.spinup_options = SpinupOptions()
        
    @staticmethod
    cdef SimulationOptions _no_alloc():
        cdef SimulationOptions wrapper = SimulationOptions.__new__(SimulationOptions, _alloc=False)
        return wrapper

    @property
    def starting_date(self):
        date = Datetime_f._no_alloc()
        wrapper.simulation_options_get_starting_date(&self._ptr, &date._ptr)
        return date.getDatetime()
        
    @starting_date.setter
    def starting_date(self, date):
        date_f = Datetime_f()
        date_f.setDatetime(date)
        wrapper.simulation_options_set_starting_date(&self._ptr, &date_f._ptr)

    @property
    def spinup_options(self):
        var = SpinupOptions._no_alloc()
        wrapper.simulation_options_get_spinup_options(&self._ptr, &var._ptr)
        return var
        
    @spinup_options.setter
    def spinup_options(self, SpinupOptions var):
        wrapper.simulation_options_set_spinup_options(&self._ptr, &var._ptr)

    @property
    def name(self):
        cdef int d
        wrapper.simulation_options_get_name_size(&self._ptr, &d)
        cdef char* var = <char *> malloc((d + 1) * sizeof(char))
        wrapper.simulation_options_get_name(&self._ptr, var, &d)
        cdef bytes py_string
        py_string = var
        free(var)
        return py_string.decode("utf-8")

    @name.setter
    def name(self, str var):
        bvar = var.encode("utf-8")
        cdef char* cvar
        cvar = bvar
        cdef int d = len(cvar)
        wrapper.simulation_options_set_name(&self._ptr, cvar, &d)