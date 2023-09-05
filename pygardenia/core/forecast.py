import pygardenia.wrappers.forecast as wrapper
from pygardenia.core.base import _check_kwargs
import datetime

class Forecast(wrapper.Forecast):
    def __new__(cls, **kwargs):
        return super().__new__(cls, **kwargs)

    def __init__(
            self,
            emission_date: datetime.datetime = None,
            scope: datetime.timedelta = datetime.timedelta(1),
            **kwargs
        ):
        super().__init__()

        _check_kwargs(
            kwargs,
            [
                "emission_date", "scope"
            ]
        )

        self.emission_date = emission_date
        self.scope = scope
