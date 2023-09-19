from typing import Optional
import pygardenia as pg

class Pumping:
    """
    Pumping class.
    
    :param river: Defaults to None.
    :param groundwater: Defaults to None.
    """
    river: Optional[dict | pg.PumpingReservoir] = None
    groundwater: Optional[dict | pg.PumpingReservoir] = None
    