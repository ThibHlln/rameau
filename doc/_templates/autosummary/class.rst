{{ fullname | escape | underline }}

.. currentmodule:: {{ module }}

.. autoclass:: {{ objname }}

   {% block methods %}

   {% set ns = namespace(custom_methods=false) %}

   {% for item in methods %}
      {%- if not item in ['clear',
                           'get',
                           'items',
                           'keys',
                           'pop',
                           'popitem',
                           'setdefault',
                           'update',
                           'values',
                           '__init__'
                           ] %}
          {% set ns.custom_methods = true %}
      {% endif %}
   {%- endfor %}

{% if ns.custom_methods %}
Methods
-------

.. autosummary::
  :nosignatures:
  :toctree: ../methods
  :template: autosummary/method.rst
{% for item in methods %}
  {%- if not item in ['clear',
                       'get',
                       'items',
                       'keys',
                       'pop',
                       'popitem',
                       'setdefault',
                       'update',
                       'values',
                       '__init__'
                       ] %}
      ~{{ name }}.{{ item }}
  {% endif %}
{%- endfor %}
{% endif %}
{% endblock %}

{% block attributes %}
{% if attributes %}
Attributes
----------

.. autosummary::
  :nosignatures:
  :toctree: ../attributes
  :template: autosummary/attribute.rst
{% for item in attributes %}
  ~{{ name }}.{{ item }}
{%- endfor %}
{% endif %}
{% endblock %}