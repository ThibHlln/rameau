=====================
Groundwater reservoir
=====================

Notations
---------

* :math:`H_t` (mm): water level
* :math:`H_g^i` (mm): groundwater reservoir water level

* :math:`t_{1/2}^{g1}` (month): base flow half-life
* :math:`t_{1/2}^{g2}` (month): drainage half-life
* :math:`t_{1/2}^{go}` (unit of time step): overflow half-life
* :math:`H_o^g` (mm): overflow threshold of the groundwater reservoir

* :math:`Q_i` (mm.s:sup:`-1`): recharge rate
* :math:`Q_b` (mm.s:sup:`-1`): base flow rate
* :math:`Q_d` (mm.s:sup:`-1`): drainage rate

Equations
---------

The groundwater reservoir water level :math:`H_g` (mm) varies
according to an exponentially draining:

.. math::
    :label: eq:H_g

    \frac{dH}{dt} & = -q_1 -q_2 \\
    q_1 & = \frac{H}{\tau^{1}} \\
    q_2 & = \frac{H}{\tau^{2}}

with :math:`q_1`  (mm.s:sup:`-1`) the instanteneous baseflow flowing in the river and
:math:`q_2` (mm.s:sup:`-1`) the instantaneaous drainage eventually flowing in 
the underlying groundwater reservoir.

:math:`\tau_{1}` (s) and :math:`\tau_{2}` (s) are two time constant defining the
exponential decay of the groundwater reservoir water level. They are
related to the half-life parameter :math:`t_{1/2}^{1}` (month) and
:math:`t_{1/2}^{2}` (month) through the relation:

.. math::

    \tau_{1} = (30.41 \cdot 86400)\frac{t_{1/2}^{1}}{\ln(2)}.
    \tau_{2} = (30.41 \cdot 86400)\frac{t_{1/2}^{2}}{\ln(2)}.

In |pygardenia|, the groundwater reservoir is fed at the beginning of each time
step of duration :math:`\Delta t` by a sudden inflow of seepage :math:`Q_s`
coming from the soil reservoir in the form of a Dirac. At the beginning of each
time step (:math:`t = 0`), :math:`H(t=0) = H_0 = H_p + Q_s`, with :math:`H_p`
the value of :math:`H` at the end of the previous time step.

Equation :eq:`eq:H_g` can be rewritten as follows:

.. math::
    :label: eq:H_g2

    \frac{dH}{dt} & = -\frac{H}{\tau^{g}} \\
    \tau_g & = \frac{\tau_1\tau_2}\frac{\tau_1 + \tau_2}

The analytical solution of equation :eq:`eq:H_g2` is:

.. math::

    H(t) = H_0 \exp \left( -\frac{\Delta t}{\tau_{g}} \right)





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
