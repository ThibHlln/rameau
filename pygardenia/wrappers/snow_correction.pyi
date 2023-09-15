from typing import Optional
import pygardenia as pg

class SnowCorrection:
    """
    SnowCorrection class.

    :param rainfall:  Defaults to None.
    :param pet: Default to None.
    """
    def __init__(
            self,
            rainfall: Optional(dict | pg.Parameter) = None,
            pet: Optional(dict | pg.Parameter) = None,
            temperature: Optional(dict | pg.Parameter) = None,
        ) -> None:
        self.rainall: pg.Parameter
        self.pet: pg.Parameter
        self.temperature: pg.Parameter