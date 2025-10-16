.. include:: ../notations/notations.rst

.. _influence_parameters:

=========
Influence
=========

To take into account multiple influences (see :ref:`multiple_influences`) in
|rameau|, the user needs to provide input data for each influence that will
contribute to the simulated groundwater level time series.

Influences require the same set of parameters than pumping (see
:ref:`pumping_parameters`). 

.. code-block:: toml

    [watershed.1]
    # First influence
    pumping.groundwater.1.coefficient = { value = 1.0, opti = false }
    pumping.groundwater.1.halflife_rise = { value = 0.5, lower = 0.05, upper = 10.0, opti = false, sameas = 0 }
    pumping.groundwater.1.halflife_fall = { value = 0.5, lower = 0.05, upper = 10.0, opti = false, sameas = 0 }
    # Second influence
    pumping.groundwater.2.coefficient = { value = 1.0, opti = false }
    pumping.groundwater.2.halflife_rise = { value = 0.5, lower = 0.05, upper = 10.0, opti = false, sameas = 0 }
    pumping.groundwater.2.halflife_fall = { value = 0.5, lower = 0.05, upper = 10.0, opti = false, sameas = 0 }
