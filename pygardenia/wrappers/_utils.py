def _construct_type(var, Partype):
    if isinstance(var, dict):
        svar = Partype(**var)
    elif isinstance(var, Partype):
        svar = var
    return svar

def _check_kwargs(kwargs_in, kwargs_ref):
    kwargs_ref.append("_alloc")
    for key in kwargs_in:
        if key not in kwargs_ref:
            raise KeyError("Key {0} doesn't exists.".format(key))
