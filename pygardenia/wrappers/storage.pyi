from typing import Optional
import pygardenia as pg

class Storage:
    """
    Storage class.

    :param coefficient: Storage coefficient parameter. Defaults to None.
    :param regression: True for optimizing the storage coefficient
        through regression rather than by boundary-based optimization.
        Default to True.
    """
    def __init__(
            self,
            coefficient: Optional[dict | pg.Parameter] = None,
            regression: bool = True,
        ) -> None:
        self.coefficient: pg.Parameter
        self.regression: bool