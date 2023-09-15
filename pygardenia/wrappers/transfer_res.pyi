from typing import Optional
import pygardenia as pg

class TransferReservoir:
    """
    Tranfser Reservoir.
    
    :param runsee: Defaults to None.
    :param halflife: Defaults to None.
    :param overflow: Defaults to None.
    """
    def __init__(
            self,
            runsee: Optional(dict | pg.Parameter) = None,
            halflife: Optional(dict | pg.Parameter) = None,
            overflow: Optional(dict | pg.Overflow) = None,
        ) -> None:
        self.runsse: pg.Parameter
        self.halflife: pg.Parameter
        self.overflow: pg.Overflow