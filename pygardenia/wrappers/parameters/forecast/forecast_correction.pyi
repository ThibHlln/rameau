from pygardenia.wrappers._base_wrapper_class import _BaseWrapperClass

class ForecastCorrection(_BaseWrapperClass):
    """
    ForecastCorrection class.
    
    :param halflife: Defaults to 0.
    """
    def __init__(
        self,
        halflife: float = 0,
    ) -> None:
        self.halflife: float
    