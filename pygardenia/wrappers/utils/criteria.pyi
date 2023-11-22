from pygardenia.wrappers._base_wrapper_class import _BaseWrapperClass

class CriteriaGroundwater(_BaseWrapperClass):
    """
    CriteriaGroundwater class.
    """
    def __init__(self) -> None:
        self.nse: float
    
class CriteriaRiverflow(_BaseWrapperClass):
    """
    CriteriaRiverflow class.
    """
    def __init__(self) -> None:
        self.nse: float
        self.kge: float
        self.kge_2012: float
        self.nse_sqrt: float
        self.kge_sqrt: float
        self.kge_2012_sqrt: float
        self.nse_log: float
        self.kge_log: float
        self.kge_2012_log: float
        self.ratio: float