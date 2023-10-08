from pygardenia.wrappers._base_wrapper_class import BaseWrapperClass

class CriteriaGroundwater(BaseWrapperClass):
    """
    CriteriaGroundwater class.
    """
    def __init__(self) -> None:
        self.nash: float
    
class CriteriaRiverflow(BaseWrapperClass):
    """
    CriteriaRiverflow class.
    """
    def __init__(self) -> None:
        self.nash: float
        self.kge: float
        self.kge_2012: float
        self.nash_sqrt: float
        self.kge_sqrt: float
        self.kge_2012_sqrt: float
        self.nash_log: float
        self.kge_log: float
        self.kge_2012_log: float
        self.ratio: float