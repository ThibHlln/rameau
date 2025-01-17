.. currentmodule:: rameau
.. default-role:: obj

===========================
Main principles of |rameau|
===========================

How the model works
===================

|rameau| is a semi-distributed hydrological model that describes a watershed
as a cluster of sub-watershed connected to each other. A lumped model 
represents the water cycle inside each sub-watershed. The model simulates the
water cycle throuth at most four reservoirs the flow into each other that 
represents respectivley:

* the snowpack inside which snow melting can occurs
* the first centimeters of soil in which evapotranspiration occurs
(zone of influence of vegetation roots)
* an intermediate zone that produces surface runoff and infiltration
* one or several aquifer layers which produces baseflows towards the river

Lumped models take as input meteorological data (rainfall, |PET, snow,
temperature) as water levels in mm. Outpus from the reservoirs are expressed in
mm and then converted in m3/s for river flow or in meter for groundwater levels

The model performs a water balance in mm between the inputs and
the outputs (flows or |AET|) at each computational time step.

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

Model can be built either through a `TOML configuration file <:ref:_tomlfile>`_
or by using the API.

Building a model rely on several steps. First, `input data <:ref:_input>`_ need
to be provided. Then, the user needs to define the cluster of `watersheds
<:ref:_watershed>` in the model. The way how these watersheds are interconnected
between each other to form the stream network needs to be provided through
`a branch tree <:ref:_tree>`_.

Before to use the model, several settings related to the operating mode of |rameau| needs
to be defined. There are three operating mode when using |rameau|:

* The `simulation mode <:ref:_simulation>`_ to run a single simulation.
* The `optimization mode <:ref:_optimization>`_ to optimize the model parameters through
a bound-constrained iterative method.
* The `forecast mode <:ref:_forecast>`_ to issue an ensemble forecast.

How to use the model
====================

You can use |rameau| either through the command line interface (cli) or through the
API. The command line interface is a convenient way to run simulations without
writing code. The API is more flexible and allows you to build more complex
models and use the Python ecosystem.

Using |rameau| through the cli
------------------------------

To use |rameau| through the cli, you to pass the TOML configuration file to the
as an argument to run the model::

.. code-block:: bash

    rameau my_model.toml

For operating a single simulation, optimization and forecast mode needs to be
deactivated by setting the ``maxit`` key to zero and the ``forecast`` key to
false.

.. code-block:: toml

    [optimization]
    maxit = 0
    [forecast]
    forecast = false

For operating an optimization, turn the ``maxit`` key to a positive integer.
For operating a forecast, turn the ``forecast`` key to true. Both optimization
and forecast mode are compatible: an optimization will be perform before the
forecast.

Once the model is done, the cli `outputs <:ref:_outputs>`_ are generated in a
specific folder depending on the simulation name. Outputs depends on the
operating mode.

Using |rameau| through the API
------------------------------

Model can be created through the Python API from a TOML file. 
