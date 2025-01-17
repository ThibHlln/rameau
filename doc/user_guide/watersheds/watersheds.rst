:ref:`_watershed`

====================
Building a watershed
====================

In |rameau|, a watershed is defined by a set of settings and physical parameters
that needs to be filled in. All settings and physical parameters are optional.
If they are not filled in, default values are set in the model.

All watershed are identified by an identifier in the form of an integer. In the
TOML file configuration, the identifier appears in the table describing the
watershed. For example, parameter keys for the watershed with identifer 1
will be filled in the table ``[watershed.1]``. The identifier is the number
assigned to the watershed in the branch tree file (see :ref:`_tree`).

Each watershed is described in the TOML configuration file by a table with the
prefix ``watershed`` followed by the identifier of the watershed. The identifier
is the number assigned to the watershed in the branch tree file. A special
identifier is ``all`` which is used to describe the physical parameters of all
watersheds at once. The physical parameters are described by keys in the
watershed table. The keys are the same for all watersheds and are used to
describe the physical parameters of each watershed in the model. If the same
parameter appears in the subsquent watershed tables, the value is overwritten by
the new value.

Physical parameters are either single float values or tables with keys. These
tables correspond to the `Paramater` class in the API and contains at most 6
keys: `value`, `lower`, `upper`, `opti`,  and `sameas`. See `Parameter` for a
detailed description of the keys, including default values.

Watershed settings
==================

Name
----

The name of a watershed is defined by the ``name`` key. Outputs uses this name
to identify the watershed in their headers (see :ref:`_outputs`). Default value
is ``Watershed #``, with ``#`` the identifier of the watershed.

.. code-block:: toml

    [watershed.1]
    name = "My watershed" # Default value would be "Watershed 1"

Is_confluence
-------------

``is_confluence`` is a boolean key that define if the watershed is a confluence.
A confluence is only a junction point in the stream network were no computation
occurs.

.. code-block:: toml

    [watershed.1]
    is_confluence = false # Default to false

Physical parameters
===================

Physical parameters are divided into several categories:

* `Meteorological parameters <:ref:_meteo>`_ 
* `Forecast parameters <:ref:_forecast_parameters>`_
* `Correction parameters <:ref:_correction_parameters>`_
* `River parameters <:ref:_river_parameters>`_
* `Soil reservoirs parameters <:ref:_soil_reservoir_parameters>`_
* `Transfer reservoir parameters <:ref:_transfer_reservoir_parameters>`_
* `Groundwater parameter <:ref:_groundwater>`_
* `Snow parameters <:ref:_snow_parameters>`_
* `Pumping parameters <:ref:_pumping_parameters>`_
