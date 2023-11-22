from pygardenia.wrappers._base_wrapper_class import _BaseWrapperClass
from datetime import datetime
from typing import Optional

class SpinupOptions(_BaseWrapperClass):
    """
    SpinupOptions class.

    :param cycles: Defaults to 0. 
    :param starting_date: Defaults to None.
    :param ending_date: Defaults to None. 
    """
    def __init__(
        self,
        cycles: int = 0,
        starting_date: Optional[datetime] = None,
        ending_date: Optional[datetime] = None
    ) -> None:
        self.cycles: int
        self.starting_date: datetime
        self.ending_date: datetime