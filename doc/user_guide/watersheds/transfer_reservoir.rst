==================
Transfer reservoir
==================

These notes take up and complete the elements already described in the previous user guide of
the :program:`rameau` software :cite:p:`1984:roche_simulation, 2014:thiery_gardenia`.

Instanteneous runoff :math:`q_r` (:math:`\mathrm{mm.s^{-1}}`) and seepage
:math:`q_s` (:math:`\mathrm{mm.s^{-1}}`) take place simultaneously according to
two types of reservoir draining:

.. math::

    q_r &= \frac{H^2}{\tau H_{rs}} \\
    q_s &= \frac{H}{\tau}.

:math:`\tau` (s) is a time constante defining the exponential decay of 
the water level in the reservoir :math:`H` (mm). :math:`\tau` is related
to the half-life parameter :math:`t_{1/2}` (month) through the relation:

.. math::

    \tau = (30.41 \cdot 86400)\frac{t_{1/2}}{\ln(2)}.

:math:`H_{rs}` (-) is the water level leading to an equal distribution
between :math:`q_r` and :math:`q_s`. If :math:`H > H_{rs}`, the rapid
flow :math:`q_r` is preponderant. If :math:`H < H_{rs}`, the slow flow
:math:`q_s` is preponderant.

:math:`H` decreases during a time step according to the following equation:

.. math::
    :label: eq:H

    \frac{dH}{dt} = -q_r -q_s.

In |rameau|, the transfer reservoir is fed at the beginning of each
time step of duration :math:`\Delta t` by a sudden inflow of effective
rainfall :math:`R_e` coming from the soil reservoir in the form of a
Dirac. At the beginning of each time step (:math:`t = 0`), :math:`H(t=0)
= H_0 = H_p + R_e`, with :math:`H_p` the value of :math:`H` at the end
of the previous time step.

Eventually overflow may occur if the overflow threshold parameter
:math:`H_o` is strictly greater than 0. In this case, if
:math:`H_0 > H_o`, the overflow :math:`Q_o` is produced according to a linear
exponential draining of half-life :math:`t_{1/2}^o` (unit in number of time
step) and :math:`H_0` is updated in consequence:

.. math::

    Q_o &= \frac{H_0 - H_{o}}{T_o} \\
    H_1 &= max(H_0 - Q_o, 0.) \\
    Q_o &= H_1 - H_0

with 

.. math::

    T_{o} = \frac{1}{1 - \exp \left(-\frac{\ln2}{t_{1/2}^{o}} \right)}.

The analytical solution of the equation :eq:`eq:H` is:

.. math::

    H(t) &= \frac{AH_{rs}\exp \left (\frac{-t}{\tau} \right )}{1 - A\exp \left (\frac{-t}{\tau} \right )} \\
       A &= \frac{1}{1 + \frac{H_{rs}}{H_0}}.

Integrating :math:`q_s` between 0 and :math:`\Delta t` gives the 
water flowing during the time step :math:`Q_s`:

.. math::

    Q_s & = H_{rs}\ln \left ( \frac{1 - A \exp \left (-\frac{\Delta t}{\tau} \right )}{1 - A} \right ) \\
        & = H_{rs}\ln \left ( 1 + \frac{H_0}{H_{rs}} \left (1 - A\exp \left(-\frac{\Delta t}{\tau} \right ) \right ) \right ) \\
        & = H_{rs}\ln \left ( 1 + \frac{H_0}{T_{h}H_{rs}} \right )

with:

.. math::

    T_{h} = \frac{1}{1 - \exp \left(-\frac{\Delta t}{\tau} \right)}.

Mass conservation gives :

.. math::

    Q_{r} & = (H_0 - H(\Delta t)) - Q_s \\
          & = H_0 - H_0\frac{T_h - 1}{T_h + \frac{H_0}{H_{rs}}} - H_{rs}\ln \left (1 + \frac{H_0}{H_{rs}T_h} \right ).

.. _transfer_reservoir_parameters:
Physical parameters
===================

Runoff/seepage ratio
--------------------

.. code-block:: toml

    [watershed.1]
    transfer.runsee = { lower = 0.10000, upper = 2.5000000000000000E+3, opti = true, sameas = 0 }

Transfer halflife time
----------------------

.. code-block:: toml

    [watershed.1]
    transfer.halflife = { lower = 0.01000, upper = 10.00000, opti = true, sameas = 0 }

Overflow halflife fate
----------------------

.. code-block:: toml

    [watershed.1]
    transfer.overflow.loss = "no" # "groundwater"

Overflow threshold
------------------

.. code-block:: toml

    [watershed.1]
    transfer.overflow.threshold = { value = 0.00000, lower = 0.00000, upper = 9.9990000000000000E+3, opti = false, sameas = 0 }

Overflow halflife time
----------------------

.. code-block:: toml

    [watershed.1]
    transfer.overflow.halflife = { value = 0.00000, lower = 0.00100, upper = 20.00000, opti = false, sameas = 0 }