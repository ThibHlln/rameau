import pygardenia.wrappers.storage as wrapper
from pygardenia.core.base import _construct_type, _check_kwargs
import pygardenia as pg

class Storage(wrapper.Storage):
    def __new__(cls, **kwargs):
        return super().__new__(cls, **kwargs)

    def __init__(
            self,
            coefficient: dict | pg.Parameter = None,
            regression: bool = None,
            **kwargs
        ):
        super().__init__()

        _check_kwargs(
            kwargs,
            ["coefficient", "regression"]
        )

        if coefficient is not None:
            self.coefficient = _construct_type(coefficient, pg.Parameter)

        if isinstance(regression, bool):
            self.regression = regression
