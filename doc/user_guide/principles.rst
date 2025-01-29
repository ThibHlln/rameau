.. include:: notations/notations.rst

===============
Main principles
===============

How the model works
===================

|rameau| is a semi-distributed hydrological model that describes hydrological
systems as a cluster of watersheds connected to each other from upstream to
downstream. A lumped-parameters model simulates the water cycle in each
watershed using at most four reservoirs flowing into each other. Each
reservoir corresponds to a component of the hydrological system:

* a :ref:`snow-reservoir` inside which snow melting can
  occurs,
* a :ref:`soil-reservoir` that represents the first
  centimeters of soil in which evapotranspiration occurs (zone of influence of
  vegetation roots),
* an intermediate zone in the form of a :ref:`transfer-reservoir` that produces
  surface runoff and infiltration
* one or several :ref:`groundwater-reservoirs`
  connected to each other to form a Nash cascade for simulating multilayer aquifer
  systems, which in turn produces baseflows towards the river.

Lumped-parameters models take as inputs meteorological data (rainfall, |PET|,
snow, temperature) as water levels in mm. The model performs a water balance in
mm between the inputs and the outputs (flows or |AET|) at each computational
time step. Reservoir output flows are converted in |m3/s| to simulate
the river flow at the outlet of the simulated watershed.

The calculation involves two functions traditionally known as the production
function and the transfer function.

The production function identify which water quantity will be 
brought to the model and which will be evaporated or infiltrated
in the deeper soil layers for getting out later at the outlet of the
watershed. The production function occurs in the soil reservoir.

The transfer function identity when the water that was not evaporated
will go out at the outlet of the watershed or will reach the aquifer. The
transfer function occurs in the transfer and groundwater reservoirs.

How to build a model
====================

Model can be built either through a :ref:`tomlfile`
or by using the API.

Building a model rely on several steps. First, :ref:`input-data` must be
provided. Then, the user defines the cluster of :ref:`watersheds <watersheds>` simulated by
the model. The way how these watersheds are interconnected between each other to
form the stream network is provided by :ref:`the branch tree <tree>`. The
branch tree is optional if only a single watershed is smulated.

Before to use the model, several settings related to the operating mode of
|rameau| needs to be defined. There are three operating mode when using
|rameau|:

* the :ref:`simulation` mode to run a single simulation,
* the :ref:`Optimization <optimization>` mode to perform a parameter estimation,
* the :ref:`forecast` mode to issue an ensemble forecast.

How to use the model
====================

You can use |rameau| either through the command line interface (cli) or through the
API. The command line interface is a convenient way to run simulations without
writing code. The API is more flexible and allows you to build more complex
models and use the Python ecosystem.

Using |rameau| through the cli
------------------------------

To use |rameau| through the cli, you to pass the TOML configuration file to the
as an argument to run the model:

.. code-block:: bash

    ./rameau my_model.toml

For operating a single simulation, optimization and forecast mode needs to be
deactivated by setting the ``maxit`` key to zero and the ``forecast`` key to
false.

.. code-block:: toml

    [optimization]
    maxit = 0
    [forecast]
    forecast = false

For operating an parameter estimation, turn the ``maxit`` key to a positive
integer. For operating a forecast, turn the ``forecast`` key to true. Both
optimization and forecast mode are compatible: a parameter estimation will be
perform before the forecast.

Once the model is done, :ref:`outputs` are generated in a specific folder
depending on the simulation name. Outputs depends on the operating mode.

Using |rameau| through the API
------------------------------

Model can be created through the Python API from scratch of by using a TOML
file.
