from pydantic import BaseModel

class Parameter(BaseModel):
    """
    Parameter class.

    :param value: Value of the parameter, defaults to 0.
    :param opti: Set to True for optimizing this parameter, defaults to False.
    :param lower: Lower bound value in case of optimization, defaults to 0
    :param upper: Upper bound value in case of optimization, defaults to 0.
    :param sameas: Not implemented yet.
    """
    value: float = 0
    opti: bool = False
    lower: float = 0
    upper: float = 0
    sameas: int = 0
    
    def to_dict(self) -> dict: ...