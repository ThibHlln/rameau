from pygardenia.wrappers._base_wrapper_class import _BaseWrapperClass
from typing import Optional
import pygardenia.core as pg

class GroundwaterReservoir(_BaseWrapperClass):
    """
    GroundwaterReservoir class.

    :param halflife_baseflow: Time required for the baseflow rate to be
        halved in the absence of reservoir feed. Defaults to None.
    :param halflife_drainage: Time required for the drainage rate to be
        halved in the absence of reservoir feed. Defaults to None.
    :param exchanges: Factor applied to the flow rate at the outlet of the
        underground reservoir. If the value of this parameter is negative, the
        resulting flow leaves the system. If positive, the resulting flow is added
        to the reservoir outlet flow. Default to None.
    :param overflow: Parameters controlling a possible flow above a threshold.
    """
    def __init__(
        self,
        halflife_baseflow: Optional[dict | pg.Parameter] = None,
        halflife_drainage: Optional[dict | pg.Parameter] = None,
        exchanges: Optional[dict | pg.Parameter] = None,
        overflow: Optional[dict | pg.Overflow]= None
    ) -> None:
        self.halflife_baseflow: pg.Parameter
        self.halflife_drainage: pg.Parameter
        self.exchanges: pg.Parameter
        self.overflow: pg.Parameter