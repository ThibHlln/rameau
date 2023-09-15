from typing import Optional
import pygardenia as pg

class Correction:
    """
    Correction class.

    :param area: Correction factor for elementary watershed area (-).
    :param rainfall: Rainfall correction factor (%)
    :param pet: PET correction factor (%)
    """
    area: pg.Parameter
    rainfall : pg.Parameter
    pet : pg.Parameter
    def __init__(
            self,
            area: Optional[dict | pg.Parameter] = None,
            rainfall: Optional[dict | pg.Parameter] = None,
            pet: Optional[dict | pg.Parameter] = None
        ) -> None: ...
    