=====================
Groundwater reservoir
=====================

Single output
-------------

The groundwater reservoir water level :math:`H` (mm) varies
according to an exponentially draining:

.. math::
    :label: eq:H_g

    \frac{dH}{dt} = -\frac{H}{\tau^{1}}

:math:`\tau_{1}` (s) is a time constante defining the exponential decay of the
groundwater reservoir water level. :math:`\tau` is related to the
half-life parameter :math:`t_{1/2}^{1}` (month) through the relation:

.. math::

    \tau_{1} = (30.41 \cdot 86400)\frac{t_{1/2}^{1}}{\ln(2)}.

In |pygardenia|, the groundwater reservoir is fed at the beginning of each time
step of duration :math:`\Delta t` by a sudden inflow of seepage :math:`Q_s`
coming from the soil reservoir in the form of a Dirac. At the beginning of each
time step (:math:`t = 0`), :math:`H(t=0) = H_0 = H_p + Q_s`, with :math:`H_p`
the value of :math:`H` at the end of the previous time step.

The analytical solution of the equation :eq:`eq:H_g` is:

.. math::

    H(t) = H_0 \exp \left( -\frac{\Delta t}{\tau_{1}} \right)

The instanteneous baseflow :math:`q_b (mm)` flowing in the river is:

.. math::
    
    q_b = - \frac{dH}{dt} = \frac{H_0}{\tau_{1}} \exp \left( -\frac{\Delta t}{\tau_{1}} \right)

Integrating :math:`q_b` between 0 and :math:`\Delta t` gives the volume
of water flowing during the time step :math:`Q_b`:

.. math::

    Q_b & = H_0 \left [ 1 - \exp \left( -\frac{\Delta t}{\tau_{1}} \right) \right ] \\
        & = \frac{H_0}{T_b}

with:

.. math::

    T_b = \frac{1}{1 - \exp \left ( -\frac{\Delta t}{\tau_{1}} \right )

Using a TOML configuration file
-------------------------------

.. code-block:: toml

    groundwater.weight = 1.00000
    groundwater.obslim = [ 0.00000, 0.00000 ]
    groundwater.observed_reservoir = 1
    groundwater.base_level = { opti = true }
    groundwater.storage.regression = true
    groundwater.storage.coefficient = { lower = 0.10000, upper = 80.00000, opti = true, sameas = 0 }
    groundwater.1.halflife_baseflow = { lower = 0.00100, upper = 15.00000, opti = true, sameas = 0 }
    groundwater.1.halflife_drainage = { lower = 0.00100, upper = 50.00000, sameas = 0 }
    groundwater.1.exchanges = { lower = -60.00000, upper = 60.00000, sameas = 0 }
    groundwater.1.overflow.threshold = { value = 0.00000, lower = 0.00000, upper = 9.9990000000000000E+3, opti = false, sameas = 0 }
    groundwater.1.overflow.halflife = { value = 0.00000, lower = 0.00100, upper = 20.00000, opti = false, sameas = 0 }
    groundwater.2.halflife_baseflow = { lower = 0.00100, upper = 50.00000, sameas = 0 }
    groundwater.2.halflife_drainage = { value = 0.00000, lower = 0.05000, upper = 50.00000, opti = false, sameas = 0 }
    groundwater.2.exchanges = { value = 0.00000, lower = -20.00000, upper = 20.00000, opti = false, sameas = 0 }
    groundwater.2.overflow.threshold = { value = 0.00000, lower = 0.00000, upper = 9.9990000000000000E+3, opti = false, sameas = 0 }
    groundwater.2.overflow.halflife = { value = 0.00000, lower = 0.00100, upper = 20.00000, opti = false, sameas = 0 }
