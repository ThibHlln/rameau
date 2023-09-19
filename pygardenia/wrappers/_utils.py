import datetime

def _raise_type_error(var):
    raise TypeError(f"Type {type(var)} not allowed.")

def _construct_type(var, Partype):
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