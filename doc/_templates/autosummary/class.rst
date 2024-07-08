{{ fullname | escape | underline}}

.. currentmodule:: {{ module }}

.. autoclass:: {{ objname }}

   {% set skips = [
      'clear', 'get', 'items', 'keys', 'pop',
      'popitem', 'setdefault', 'update', 'values',
      '__init__'] %}

   {% set ns = namespace(custom_methods=false) %}

   {% for item in methods %}
      {%- if not item in skips %}
          {% set ns.custom_methods = true %}
      {% endif %}
   {%- endfor %}

   {% block methods %}

   {% if ns.custom_methods %}
   .. rubric:: {{ _('Methods') }}

   .. autosummary::
      :toctree: ../methods

      {% for item in methods %}
         {%- if not item in skips %}
             ~{{ name }}.{{ item }}
         {% endif %}
      {%- endfor %}
      {% endif %}
      {% endblock %}

      {% block attributes %}
      {% if attributes %}
   .. rubric:: {{ _('Attributes') }}

   .. autosummary::
      :toctree: ../attributes

      {% for item in attributes %}
         ~{{ name }}.{{ item }}
      {%- endfor %}
      {% endif %}
      {% endblock %}