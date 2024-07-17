============
Introduction
============

Pygardenia is a semi-distributed lumped-parameter hydrological model dedicated
to the simulation of river flow and groundwater level over a watershed. This
watershed may be defined as a set of nested heterogeneous sub-catchment. 

In each sub-catchment, from meteorological inputs (rainfall, |PET|, temperature)
a lumped-parameter model computes:

- The local river flow at the outlet of the sub-catchment
- The groundwater level at a specific point of the underlying sub-catchment aquifer.

Accumulation and melting of snow may be taken into account as well as effects of
river and/or groundwater pumping.

The total riverflow at the outlet of the watershed is computed according 
to the sub-catchment hierarchy.

Local river flow of each sub-catchment are computed through flow through 
a succesion of reservoirs.


Définition, brève description

Principe de fonctionnement général

Domaines d'application

Les entrées du modèle

Précautions à prendre
