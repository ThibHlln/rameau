========
Forecast
========

|pygardenia| is able to run an ensemble forecast. Forecast needs to be
activated in the TOML configuration file.

.. code-block:: toml

    [forecast]
    forecast = true

The date and time for which to issue a forecast is defined through the
``emission_date``key. If omitted, the default value corresponds to the last date
of the meteorological input data. The ``scope`` key is the time between the
``emission_date`` and the end of the probabilistic forecast.

|pygardenia| uses the past climatology to produce the ensemble
forecast members. Each year of the past climatology corresponds to a member.
The years to consider to form the forecast ensemble members are provided through
the ``year_members`` key. If not provided, all years in record are considered.

For example, we considers a 30-days ahead ensemble forecast issued the
2009-01-01. Inputs provide meteorological data from 2000-01-01 to 2009-12-31.
Thus, the forecast ensemble will consists in 10 simulations all starting from
2009-01-02 using the following meteorological inputs: 

* 1:sup:`st` member: from 2000-01-02 to 2000-01-31
* 2:sup:`nd` member: from 2001-01-02 to 2001-01-31
* ...
* ...
* 10:sup:`th` member: from 2009-01-02 to 2009

We could have also used the ``year_members`` key for selecting specific
years, for example 2000 and 2001 to have a 2-members ensemble forecast.
An additional member using a rain-free scenario can be added to the ensemble
by turning the ``norain`` key to true.

By default, |pygardenia| provides river flow and groundwater level ensemble
forecast outputs for each member. If the ``quantiles_output`` key is set to
true, outputs corresponds to quantiles defined by the ``quantiles`` key.
Default values for ``quantiles`` are 10%, 20%, 50%, 80% and 90%.

Two correction method are available through the correction toml files:
"no" and "halflife".

Pumping can be defined with the 


.. code-block:: toml

    [forecast]
    forecast = true
    emision_date = 2009-01-01
    scope = { days = 30 }
    year_members = [2000, 2001]
    norain = true
    quantiles_output = true
    quantiles = [25, 50, 75]
    correction = "halflife"
    pumping_date = 1999-07-01
