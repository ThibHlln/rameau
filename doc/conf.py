# Configuration file for the Sphinx documentation builder.
#
# For the full list of built-in configuration values, see the documentation:
# https://www.sphinx-doc.org/en/master/usage/configuration.html

# If extensions (or modules to document with autodoc) are in another directory,
# add these directories to sys.path here.

# -- Project information -----------------------------------------------------
# https://www.sphinx-doc.org/en/master/usage/configuration.html#project-information

project = 'pygardenia'
copyright = '2024, BRGM'
author = 'Jean-Pierre Vergnes'
release = '0.0.1'

# -- General configuration ---------------------------------------------------
# https://www.sphinx-doc.org/en/master/usage/configuration.html#general-configuration

extensions = [
    'sphinxcontrib.bibtex',
    'sphinx.ext.duration',
    'sphinx.ext.doctest',
    'sphinx.ext.autodoc',
    'sphinx.ext.autosummary',
    'sphinx.ext.napoleon',
    'sphinx.ext.mathjax',
    'sphinx.ext.doctest',
    'sphinx.ext.viewcode'
]

templates_path = ['_templates']
exclude_patterns = ['_build', 'Thumbs.db', '.DS_Store']

bibtex_bibfiles = ['refs.bib']
bibtex_reference_style = 'author_year'

#napoleon_use_admonition_for_example = True

doctest_global_setup = """import pandas as pd
import numpy as np
import pygardenia.core as pg
"""

# -- Options for HTML output -------------------------------------------------
# https://www.sphinx-doc.org/en/master/usage/configuration.html#options-for-html-output

html_theme = 'pydata_sphinx_theme'
html_static_path = ['_static']

rst_prolog = """
.. |PET| replace:: :abbr:`PET (Potential EvapoTranspiration)`
html_css_files = ['custom.css']

html_sidebars = {}

html_baseurl = f'https://hydrogr.github.io/{project.replace("-", "/")}'
# html_logo = f'pygardenia_logo.svg'
# html_favicon = 'pygardenia_favicon.ico'

html_permalinks_icon = '<span class="fa fa-link">'

html_theme_options = {
    "logo": {
        "text": 'pygardenia'
    },
    "icon_links": [
        {
            "name": "GitLab",
            "url": f"https://gitlab.brgm.fr/brgm/codes-hydrogeologiques/gardenia9",
            "icon": "fa-brands fa-gitlab",
            "type": "fontawesome",
        }
    ],
    "show_prev_next": False,
    "show_toc_level": 1,
    # "show_nav_level": 2,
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

html_use_smartypants = True

html_domain_indices = True
html_use_index = True
html_split_index = False

html_show_sourcelink = False
"""
