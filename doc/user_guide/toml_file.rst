.. currentmodule:: pygardenia.core

======================
Writing your TOML file
======================

Pygardenia uses the TOML configuration file format (https://toml.io/en/) to
describe and save all the settings and physical parameters related to a model.

The Pygardenia config file is basically divided into two parts related to 
the general settings and to the physical parameters of each watershed.

General settings
================

General settings starts with the following keys at the root of the Pygardenia
config file. See also `SimulationSettings` for details.

``name``
--------

Name of the simulation.

.. code-block:: toml

    name = "My Simulation"

``starting_date``
-----------------

Starting date of the simulation.

.. code-block:: toml

    starting_date = 1993-01-01 00:00:00.000

Spinup settings
---------------

The ``[spinup]`` table contains a ``spinup`` key, which specifies the settings
related to the simulation initialization period, also called "spin-up" or
"warm-up" period. 

``cycles``
----------

Number of initialization period cycles. In our example, the simulation
proceeds to two initialization period between 2000-01-01 and 2010-01-01 
in order to initialize the states of the reservoirs - i.e. their water 
levels.

.. code-block:: toml

    [spinup]
    cycles = 2


``starting_date``
-----------------

Starting date of the initialization period.

.. code-block:: toml

    [spinup]
    starting_date = 2000-01-01 00:00:00.000

``ending_date``
-----------------

Ending date of the initialization period.

.. code-block:: toml

    [spinup]
    ending_date = 2010-01-01 00:00:00.000

Settings relatedA "spin-up" period - also called "warm-up" period - 

See `SpinupSettings` for details.

.. code-block:: toml

    [spinup]
    starting_date = 1993-01-01 00:00:00.000
    ending_date = 1993-01-01 00:00:00.000
    cycles=  2

Optimization settings
---------------------

The ``[optimization]`` table contains a ``optimization`` key, which 
specifies the optimization settings to be used. See 
`OptimizationSettings` for a detailed descriptions of the keys. 

.. code-block:: toml

    [optimization]
    maxit = 5
    starting_date = 2000-01-01 00:00:00.000
    ending_date = 2010-12-31 00:00:00.000
    transformation = "no"
    method = "all"
    river_objective_function = "nse"
    selected_watersheds = [1, 2]
    verbose = false

Forecast settings
-----------------

See `ForecastSettings` for details.

.. code-block:: toml

    [forecast]
    scope = { days = 30 }