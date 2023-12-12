import numpy as np
from pygardenia.wrappers._base_wrapper_class import _BaseWrapperClass

class Output(_BaseWrapperClass):
    """
    Output class.
    """
    def __init__(self) -> None:
        self.data: np.ndarray[float, float]
