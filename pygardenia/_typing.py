from typing import Optional, Union, Literal
from pygardenia.core import Parameter

ParameterType = Optional[Union[dict, Parameter]]
MethodType = Literal["all", "strahler", "independent"]
TransformationType = Literal["no", "square root", "inverse", "fifth root", "log"]
ObjFunctionType = Literal["nse", "kge", "kge_2012"]