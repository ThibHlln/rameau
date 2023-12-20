import datetime
import functools

# Decotator of getter property
# Convert C++ subclass in Python class
def wrap_property(cls):
    def decorator(func):
        def factory(self):
            a = func(self)
            print("coucou", cls) # class python
            print("cucu", type(a)) # class C
            b = cls()
            return cls(**{key:getattr(a, key) for key in cls._computed_attributes})
        return factory
    return decorator

# rsetattr and rgetattr from :
# https://stackoverflow.com/questions/31174295/getattr-and-setattr-on-nested-subobjects-chained-properties/31174427#31174427
def rsetattr(obj, attr, val):
    pre, _, post = attr.rpartition('.')
    return setattr(rgetattr(obj, pre) if pre else obj, post, val)

def rgetattr(obj, attr, *args):
    def _getattr(obj, attr):
        return getattr(obj, attr, *args)
    return functools.reduce(_getattr, [obj] + attr.split('.'))

def _raise_type_error(var):
    raise TypeError(f"Type {type(var)} not allowed.")

def _build_type(var, Partype):
    if isinstance(var, dict):
        svar = Partype(**var)
        return svar
    elif isinstance(var, Partype):
        svar = var
        return svar
    else:
        _raise_type_error(var)

def _check_literal(val, auths):
    if isinstance(val, str):
        if val not in auths:
            raise ValueError(f"Value {val} not allowed.")
    else:
        _raise_type_error(val)

def _check_datetime(val):
    if not isinstance(val, datetime.datetime):
        _raise_type_error(val)

def _check_bool(val):
    if not isinstance(val, bool):
        _raise_type_error(val)
        
def _check_str(val):
    if not isinstance(val, str):
        _raise_type_error(val)

def _check_scalar(val):
    if not isinstance(val, (int, float)):
        _raise_type_error(val)

def _check_timedelta(val):
    if not isinstance(val, datetime.timedelta):
        _raise_type_error(val)