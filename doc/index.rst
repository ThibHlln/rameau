.. module:: pygardenia

************************
Pygardenia documentation
************************

**Date** : |today| **Version**: |version|

.. include:: ../README.md
   :end-before: .. end here for docs
   :parser: myst_parser.sphinx_

.. grid:: 1 1 2 2 
   :gutter: 2

   .. grid-item-card:: Getting started
      :img-top: _static/index_getting_started.svg
      :link: getting_started/index
      :link-type: doc

      New to |pygardenia| ? Check out the getting started guides. 
      They contain an introduction to |pygardenia|'s main concepts and
      links to additional tutorials.

   .. grid-item-card:: User guide
      :img-top: _static/index_user_guide.svg
      :link: user_guide/index
      :link-type: doc

      The user guide provides in-depth information on the
      key concept of |pygardenia| with useful background
      information and explanation.

   .. grid-item-card:: API reference
      :img-top: _static/index_api.svg
      :link: api
      :link-type: doc

      The reference guide contains a detailed description of the
      |pygardenia| API. The reference describes how the 
      methods work and which parameters can be used. It 
      assumes that you have an understanding of the key concepts.

.. toctree::
   :maxdepth: 1
   :hidden:

   getting_started/index
   user_guide/index
   api
   bibliography
