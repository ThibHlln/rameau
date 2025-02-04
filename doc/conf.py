# Configuration file for the Sphinx documentation builder.
#
# For the full list of built-in configuration values, see the documentation:
# https://www.sphinx-doc.org/en/master/usage/configuration.html

# If extensions (or modules to document with autodoc) are in another directory,
# add these directories to sys.path here.

# -- Project information -----------------------------------------------------
# https://www.sphinx-doc.org/en/master/usage/configuration.html#project-information

project = 'rameau'
copyright = '2024, BRGM'
author = 'Jean-Pierre Vergnes, Thibault Hallouin'
release = '0.0.4'
version = '0.0.4'

# -- General configuration ---------------------------------------------------
# https://www.sphinx-doc.org/en/master/usage/configuration.html#general-configuration

extensions = [
    'sphinx.ext.duration',
    'sphinx.ext.autodoc',
    'sphinx.ext.autosummary',
    'sphinx.ext.mathjax',
    'sphinx.ext.doctest',
    'sphinx.ext.viewcode',
    'sphinx.ext.intersphinx',
    'sphinx.ext.napoleon',
    'sphinx_design',
    'sphinxcontrib.bibtex',
    'myst_nb',
]

templates_path = ['_templates']
exclude_patterns = ['_build', 'Thumbs.db', '.DS_Store']

pygments_style = 'sphinx'
highlight_language = 'python'

default_role = 'py:obj'

rst_prolog = """
.. |UPET| replace:: :abbr:`UPET (Unsatisfied Potential EvapoTranspiration)`
.. |PET| replace:: :abbr:`PET (Potential EvapoTranspiration)`
.. |AET| replace:: :abbr:`AET (Actual EvapoTranspiration)`
.. |SWE| replace:: :abbr:`SWE (Snow Water Equivalent)`
.. |rameau| replace:: :program:`rameau`
"""

# -- Options for HTML output -------------------------------------------------
# https://www.sphinx-doc.org/en/master/usage/configuration.html#options-for-html-output

html_theme = 'pydata_sphinx_theme'
html_static_path = ['_static']

html_css_files = ['custom.css']

# html_sidebars = {}

# html_baseurl = f'https://hydrogr.github.io/{project.replace("-", "/")}'
# html_logo = f'rameau_logo.svg'
# html_favicon = 'rameau_favicon.ico'

html_permalinks_icon = '<span class="fa fa-link">'

html_theme_options = {
    "logo": {
        "text": 'rameau'
    },
    "icon_links": [
        {
            "name": "GitLab",
            "url": f"https://gitlab.brgm.fr/brgm/codes-hydrogeologiques/9",
            "icon": "fa-brands fa-gitlab",
            "type": "fontawesome",
        }
    ],
    "show_prev_next": False,
    "show_toc_level": 1,
    "show_nav_level": 1,
    "navbar_align": "content",
    "navbar_start": ["navbar-logo", "version-switcher"],
    "navbar_end": ["theme-switcher", "navbar-icon-links"],
    "footer_start": ["copyright", "sphinx-version", "last-updated"],
    "footer_end": ["corporate-logo"],
    "header_links_before_dropdown": 6,
    # "switcher": {
    #     "json_url": f"{html_baseurl}/_static/switcher.json",
    #     "version_match": version
    # },
}

html_last_updated_fmt = '%b %d, %Y'
html_use_index = True

# ----------------------------------------------------------------------
# Options for *sphinx.ext.autosummary* extension
# ----------------------------------------------------------------------
# https://www.sphinx-doc.org/en/master/usage/extensions/autosummary.html

autosummary_generate = True

# ----------------------------------------------------------------------
# Options for *sphinx.ext.autodoc* extension
# ----------------------------------------------------------------------
# https://www.sphinx-doc.org/en/master/usage/extensions/autodoc.html

autodoc_member_order = 'bysource'
#autodoc_default_options = {"members":True}#, "show-inheritance":True}
autodoc_typehints = 'none' # signature, description, none, both
autoclass_content = 'class'

# ----------------------------------------------------------------------
# Options for *sphinx.ext.napoleon* extension
# ----------------------------------------------------------------------
# https://www.sphinx-doc.org/en/master/usage/extensions/napoleon.html

napoleon_use_rtype = False


# ----------------------------------------------------------------------
# Options for *sphinx.ext.doctest* extension
# ----------------------------------------------------------------------
# https://www.sphinx-doc.org/en/master/usage/extensions/doctest.html

doctest_global_setup = """
import pandas as pd
import numpy as np
import rameau as rm
"""

# ----------------------------------------------------------------------
# Options for *sphinxcontrib.bibtex* extension
# ----------------------------------------------------------------------
# https://sphinxcontrib-bibtex.readthedocs.io/en/latest/usage.html

bibtex_bibfiles = ['refs.bib']
bibtex_reference_style = 'author_year'

# ----------------------------------------------------------------------
# Options for *sphinx.ext.intersphinx* extension
# ----------------------------------------------------------------------
# https://www.sphinx-doc.org/en/master/usage/extensions/intersphinx.html

intersphinx_mapping = {
    'sphinx': ('https://www.sphinx-doc.org/en/master/',  None),
    'python': ('https://docs.python.org/3', None),
    'numpy': ('https://docs.scipy.org/doc/numpy', None),
    'pandas': ("https://pandas.pydata.org/docs/", None),
}

intersphinx_cache_limit = 5

# Myst_nb options
jupyter_execute_notebooks = "cache"
execution_timeout = 100
