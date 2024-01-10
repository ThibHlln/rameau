from collections.abc import Mapping
def deep_get(my_dict):
    keys = list(my_dict.keys())
    keys.sort()
    for key in keys:
        m = my_dict[key]
        if isinstance(m, Mapping):
            deep_get(m)
        else:
            yield m