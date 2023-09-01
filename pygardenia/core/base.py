def _construct_type(var, Partype):
    if isinstance(var, dict):
        svar = Partype(**var)
    elif isinstance(var, Partype):
        svar = var
    return svar
