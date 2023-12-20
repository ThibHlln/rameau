def deep_get(my_dict):
    keys = list(my_dict.keys())
    keys.sort()
    for key in keys:
        if hasattr(my_dict[key], "to_dict"):
            m = my_dict[key].to_dict()
        else:
            m = my_dict[key]
        if isinstance(m, dict):
            deep_get(m)
        else:
            yield m