components = {
  'criteria':'criteria.pyx',
}

foreach name, source : components
  py.extension_module(
    name,
    [source],
    include_directories : [inc_np],
    dependencies : [dep_py, libwrapper_dep],
    install : true,
    subdir : 'pygardenia/wrappers/utils',
    link_args : link_args
  )
endforeach

python_sources = [
  '__init__.py',
]

py.install_sources(
  python_sources,
  subdir: 'pygardenia/wrappers/utils'
)