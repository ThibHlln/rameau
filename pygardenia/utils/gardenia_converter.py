import pandas as pd
import datetime
import tempfile
import os
import pathlib
import pygardenia


def _parse_file(filepath, version):
    # retrieve extension from file path
    extension = filepath.split('.')[-1]

    # read RGA/GAR file to parse
    with open(filepath, 'r', encoding='cp1252') as f:
        lines = f.read().splitlines()

    # skip lines corresponding to free text
    ignore = 0
    for i, line in enumerate(lines, start=1):
        if "--- Fin du texte libre ---" in line:
            ignore = i
            break

    lines = lines[ignore:]

    # read RGA/GAR conversion file
    df = pd.read_csv(
        os.path.join(
            os.path.dirname(__file__),
            "gardenia_converters",
            f"gardenia+{extension}+v{version}-to-v9.csv"
        ),
        delimiter='\t', encoding='cp1252', keep_default_na=False,
        header=0, skiprows=[1, 2]
    )

    # parse files
    content = {}

    for i, row in df.iterrows():
        # assign TOML endpoint(s) directly matching RGA/GAR value(s)
        if row['v9'] and row['line'] > 0:
            key_paths = row['v9'].split(',')
            indices = row['index'].split(',')
            evaluations = row['eval'].split('#')

            for key_path, index, evaluation in zip(
                    key_paths, indices, evaluations
            ):
                # assign value in the right place in the nested dictionaries
                x = lines[i].split(row['sep'])[int(index)].strip()
                if x:
                    v = eval(evaluation)
                    if issubclass(v.__class__, Exception):
                        raise v.__class__(
                            f"invalid value {str(v)} for parameter {key_path} "
                            f"in *.{extension} file line {i}"
                        )

                    content[key_path] = v

        # preprocess RGA/GAR value(s) required indirectly for TOML endpoint(s)
        if row['exec']:
            # only collect RGA/GAR values if it corresponds to an actual line
            if row['line'] > 0:
                x = lines[i].split(row['sep'])[int(row['index'])].strip()

            exec(row['exec'])

        # assign TOML endpoint(s) from preprocessed RGA/GAR value(s)
        if row['v9'] and row['line'] == -1:
            key_paths = row['v9'].split(',')
            evaluations = row['eval'].split('#')

            for key_path, evaluation in zip(key_paths, evaluations):
                content[key_path] = eval(evaluation)

    return content


def convert_rga_gar_to_toml(
        rga_file: str, gar_file: str,
        toml_file: str, csv_file: str,
        gardenia_version: str
):
    """Function to convert Gardenia RGA and GAR files to TOML file.

    Parameters
    ----------
    rga_file: `str`
        Path to the Gardenia RGA file (with extension *.rga) to parse.

    gar_file: `str`
        Path to the Gardenia GAR file (with extension *.gar) to parse.

    toml_file: `str`
        Path to the Gardenia TOML file (with extension *.toml) to create
        to store the Model settings.

    csv_file: `str`
        Path to the Gardenia CSV file (with extension *.csv) to create
        to store the connections Tree.

    gardenia_version: `str`
        Number of the version of the Gardenia model for which RGA/GAR
        files are to be parsed.

        .. warning:: Only version 8.8.* supported at the moment.

    """
    if not gardenia_version.startswith(('8.8',)):
        raise NotImplementedError(
            f"parsing for version {repr(gardenia_version)} not supported yet"
        )
    gardenia_version = '.'.join(gardenia_version.split('.')[0:2])

    # parse RGA/GAR content
    content = (
        _parse_file(rga_file, gardenia_version)
        | _parse_file(gar_file, gardenia_version)
    )

    # reorganise content into categories
    categories = [
        'files', 'input_format', 'outputs', 'spinup', 'forecast',
        'optimization', 'watershed.all'
    ]
    leaves_to_wrap = ['value', 'opti', 'lower', 'upper']

    content_categorised = {category: {} for category in categories + ['root']}

    for key_path, value in content.items():
        # reformat value based on type if necessary for TOML rendering
        if isinstance(value, datetime.timedelta):
            value = f'{{ seconds = {int(value.total_seconds())} }}'
        elif isinstance(value, str):
            value = f'"{value}"'
        elif isinstance(value, bool):
            value = f'{str(value).lower()}'
        elif value is None:
            continue

        # sort parameters in relevant category
        found = False

        for category in categories:
            if key_path.startswith(f'{category}.'):
                _key_path = key_path.split(f'{category}.')[-1]
                keys = _key_path.split('.')
                leaf = keys[-1]

                # check whether key path should be wrapped
                if leaf in leaves_to_wrap:
                    sub_path = '.'.join(keys[:-1])
                    if sub_path not in content_categorised[category]:
                        content_categorised[category][sub_path] = {leaf: value}
                    else:
                        content_categorised[category][sub_path][leaf] = value
                else:
                    content_categorised[category][_key_path] = value

                found = True
                break

        if not found:
            content_categorised['root'][key_path] = value

    # add path to tree to content
    content_categorised['files']['tree'] = f'"{csv_file}"'

    # write connection to CSV file
    pathlib.Path(os.path.dirname(csv_file)).mkdir(parents=True, exist_ok=True)
    with open(csv_file, 'w') as f:
        f.write("Watershed Downstream\n1 0\n")

    # write content to TOML file
    with open(toml_file, 'w') as f:
        for key, value in content_categorised['root'].items():
            f.write(f'{key} = {value}\n')

        for category in categories:
            f.write(f'\n[{category}]\n')
            for key, value in content_categorised[category].items():
                if isinstance(value, dict):
                    f.write(
                        f'{key} = {{ '
                        + ', '.join([f'{k} = {v}' for k, v in value.items()])
                        + ' }\n'
                    )
                else:
                    f.write(f'{key} = {value}\n')


def create_model_from_gardenia(
        rga_file: str, gar_file: str, gardenia_version: str,
        toml_file: str = None, csv_file: str = None
) -> pygardenia.core.Model:
    """Function to convert Gardenia RGA and GAR files to TOML file.

    Parameters
    ----------
    rga_file: `str`
        Path to the Gardenia RGA file (with extension *.rga) to parse.

    gar_file: `str`
        Path to the Gardenia GAR file (with extension *.gar) to parse.

    gardenia_version: `str`
        Number of the version of the Gardenia model for which RGA/GAR
        files are to be parsed.

    toml_file: `str`, optional
        Path to the Gardenia TOML file (with extension *.toml) to create
        to store the Model settings. If not provided, a temporary file
        is created.

    csv_file: `str`, optional
        Path to the Gardenia CSV file (with extension *.csv) to create
        to store the connections Tree. If not provided, a temporary file
        is created.

    Returns
    -------
    `pygardenia.core.Model`

    """
    with tempfile.NamedTemporaryFile(
            mode='w', suffix='.toml', delete=False
    ) as tmp_toml:
        with tempfile.NamedTemporaryFile(
                mode='w', suffix='.csv', delete=False
        ) as tmp_csv:
            toml_file = toml_file if toml_file else tmp_toml.name
            csv_file = csv_file if csv_file else tmp_csv.name

            convert_rga_gar_to_toml(
                rga_file=rga_file,
                gar_file=gar_file,
                toml_file=toml_file,
                csv_file=csv_file,
                gardenia_version=gardenia_version
            )

            model = pygardenia.core.Model.from_toml(toml_file)

    return model
