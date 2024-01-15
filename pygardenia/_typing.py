from typing import Optional, Union, Literal
from pygardenia.core import Parameter

ParameterType = Optional[Union[dict, Parameter]]
MethodType = Optional[Literal["all", "strahler", "independent"]]
TransformationType = Optional[Literal["no", "square root", "inverse", "fifth root", "log"]]
ObjFunctionType = Optional[Literal["nse", "kge", "kge_2012"]]