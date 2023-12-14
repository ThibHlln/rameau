from pygardenia.wrappers._base_wrapper_class import _BaseWrapperClass
from typing import Optional
import pygardenia.core as pg

class Overflow(_BaseWrapperClass):
    """
    Overflow class.
    
    :param threshold: Threshold above which flow from the reservoir occurs.
    :param halflife:  Time required for the flow rate to be
        halved in the absence of reservoir feed.
    :param loss: Only used for the transfer reservoir. This parameter indicates
        the fate of the flow above the threshold. ``loss='no'`` means the
        flow is evacuated as runoff, ``loss='groundwater'` means the flow is
        added to the infiltrattion toward the groundwater reservoir, and
        ``loss='loss'`` means the flow quits the system. Defaults to 'no'.
    """
    def __init__(
        self,
        threshold: Optional[dict | pg.Parameter] = None,
        halflife: Optional[dict | pg.Parameter] = None,
        loss: str = 'no'
    ) -> None:
        self.threshold: pg.Parameter
        self.halflife: pg.Parameter
        self.loss: str
    