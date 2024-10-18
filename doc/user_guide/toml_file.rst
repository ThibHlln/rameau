.. currentmodule:: pygardenia.core

======================
Writing your TOML file
======================

Pygardenia uses the TOML configuration file format (https://toml.io/en/) to
describe and save all the settings and physical parameters related to a model. 
This configuration file can be used either through the `Model.from_toml` 
method or by passing the file name to the cli pygardenia executable.

All settings and physical parameters have default values that are set during a
simulation run. Two fields are nevertheless mandatory when using a TOML file:
the rainfall and |PET| input data text file paths. Thus, a minimal working TOML
file is:

.. code-block:: toml

    [files]
    rainfall = "rainfall.csv"
    pet = "pet.csv"

The Pygardenia configuration file is basically divided into two parts related to
the general settings and to the physical parameters of each watershed. 

General settings
================

General settings starts with the following keys at the root of the Pygardenia
configuration file. See `SimulationSettings` for a detailed description of the
keys, including default values.

.. code-block:: toml

    # Name of the simulation.
    name = "My Simulation"
    # Starting date of the simulation.
    starting_date = 2005-01-01 00:00:00.000

File paths
----------

The ``[files]`` table contains a ``files`` key, which specifies the file
paths of the input data. ``rainfall`` and ``pet`` are required. An empty string
means no data for the input data type. If a temperature data file path is
provided, snow is automatically activated in the model. To disable snow, you
must assign an empty string or comment the line. See
`InputCollection.from_files` for a detailed description of the keys, including
default values.

.. code-block:: toml

    # Rainfall data file path.
    rainfall = "rainfall.csv"
    # PET data file path.
    pet = "pet.csv"
    # Temperature data file path.
    temperature = "temperature.csv"
    # Snow data file path.
    snow = "snow.csv"
    # Observed river flow data file path.
    riverobs = "riverobs.csv"
    # Observed groundwater level data file path.
    groundwaterobs = "groundwaterobs.csv"
    # River pumping data file path.
    riverpumping = "riverpumping.csv"
    # Groundwater level pumping data file path.
    groundwaterpumping = ""
    # Branch tree file
    tree = ""

Input format
------------

The ``[input_format]`` table contains a ``input_format`` key, which specifies
the format of the input data text files.  See `InputFormat` for a detailed
description of the keys, including default values.

.. code-block:: toml

    # Rainfall data file path.
    meteo_files = false
    # Starting date of the input data text files.
    starting_date = 2000-01-01
    # Time step of the input data text files.
    time_step = { days = 5 }

Spinup settings
---------------

The ``[spinup]`` table contains a ``spinup`` key, which specifies the settings
related to the simulation initialization period, also called "spin-up" or
"warm-up" period. Initialization period can be required to initialize model
states such as reservoir levels. See `SpinupSettings` for a detailed description
of the keys, including default values.

.. code-block:: toml

    [spinup]
    # Starting date of the initialization period.
    starting_date = 2000-01-01 00:00:00.000
    # Ending date of the initialization period.
    ending_date = 2004-12-31 00:00:00.000
    # Number of spinup cycles.
    cycles = 2

Optimization settings
---------------------

The ``[optimization]`` table contains a ``optimization`` key specifying the
optimization settings to be used. Optimization is done using a modified version
of the Rosenbrock method :cite:p:`1960:rosenbrock_automatic`. The Rosenbrock
method is a bound-constrained iterative numerical method used to find the minium
or maximum of an objective function in a multidimensional space. In Pygardenia,
the objective function corresponds to a metric measuring the match between the
simulated and observed river flows and/or groundwater levels. See
`OptimizationSettings` for a detailed description of the keys. 

In our example, the optimization is done using 40 iterations. The metrics
used in the objective function are computed from 2005-01-01 to 2010-12-31. 
The river flow metric corresponds to the |NSE| using the square root of
simulated and observed river flow values. The two watershed parameters 
are optimized at once.

.. code-block:: toml

    [optimization]
    maxit = 40
    river_objective_function = "nse"
    starting_date = 2000-01-01 00:00:00.000
    ending_date = 2010-12-31 00:00:00.000
    transformation = "square root"
    method = "all"
    selected_watersheds = [1, 2]
    verbose = false

Forecast settings
-----------------

The ``[forecast]`` table contains a ``forecast`` key specifying the forecast
settings to be used. See `ForecastSettings` for a detailed description of the
keys.

.. code-block:: toml

    [forecast]
    forecast = false
    scope = { days = 30 }
    year_members = [1999, 2000, 2001]
    correction = "no"
    pumping_date = 1999-07-01
    quantiles_output = true
    quantiles = [25, 50, 75]
    norain = true

Watershed physical parameters
-----------------------------

.. code-block:: toml

    [watershed.all]

.. code-block:: toml

    [watershed.1]
    