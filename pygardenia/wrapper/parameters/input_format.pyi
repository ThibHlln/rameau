from datetime import datetime, timedelta
from pygardenia.wrappers._base_wrapper_class import _BaseWrapperClass

class InputFormat(_BaseWrapperClass):
    """
    InputFormat class.
    """
    def __init__(
        self,
        meteo_files: bool = False,
        starting_date: datetime = datetime(1900, 1, 1),
        tstep: timedelta = timedelta(days=1)
    ) -> None:
        self.meteo_files: bool
        self.starting_date: datetime
        self.tstep: timedelta