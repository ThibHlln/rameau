from typing import Optional
import pygardenia as pg

class SnowReservoir:
    """
    SnowReservoir class.

    :param retention:  Defaults to None.
    :param melting: Default to None.
    :param degreeday: Default to None.
    :param correction: Default to None
    """
    retention: pg.Parameter
    melting: pg.Parameter
    degreeday: pg.Degreeday
    correction = pg.SnowCorrection
    def __init__(
            self,
            retention: Optional(dict | pg.Parameter) = None,
            melting: Optional(dict | pg.Parameter) = None,
            degreeday: Optional(dict | pg.Degreeday) = None,
            correction: Optional(dict | pg.SnowCorrection) = None,
        ) -> None: ...