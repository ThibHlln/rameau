=======
Pumping
=======

To activate pumping, the user needs to provide pumping data as inputs to the model. 
It is recommanded to provide pumping data in :math:`\mathrm{m^3.s^{-1}}` but the user
can use another unit as long as it provides the good parameters.

River flow
----------

In |rameau|, river pumping is directly applied at the outlet of the riverflow.

Groundwater level
-----------------

In |rameau|, river pumping is directly applied to the groundwater level.


.. _pumping_parameters:
Physical parameters
===================

River pumping coefficient
-------------------------

.. code-block:: toml

    [watershed.1]
    pumping.river.coefficient = { value = 1.00000, opti = false }

River pumping halflife time rise
--------------------------------

.. code-block:: toml

    [watershed.1]
    pumping.river.halflife_rise = { value = 0.00000, lower = 0.05000, upper = 10.00000, opti = false, sameas = 0 }

River pumping halflife time fall
--------------------------------

.. code-block:: toml

    [watershed.1]
    pumping.river.halflife_fall = { value = 0.00000, lower = 0.05000, upper = 15.00000, opti = false, sameas = 0 }

Groundwater pumping coefficient
-------------------------------

.. code-block:: toml

    [watershed.1]
    pumping.groundwater.coefficient = { value = 1.00000, opti = false }

Groundwater pumping halflife_rise
---------------------------------

.. code-block:: toml

    [watershed.1]
    pumping.groundwater.halflife_rise = { value = 0.00000, lower = 0.05000, upper = 10.00000, opti = false, sameas = 0 }

Groundwater pumping halflife_fall
---------------------------------

.. code-block:: toml

    [watershed.1]
    pumping.groundwater.halflife_fall = { value = 0.00000, lower = 0.05000, upper = 15.00000, opti = false, sameas = 0 }