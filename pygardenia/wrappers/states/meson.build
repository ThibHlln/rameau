components = {
  'states':'states.pyx',
  'states_control':'states_control.pyx',
}

foreach name, source : components
  py.extension_module(
    name,
    [source],
    include_directories : [inc_np],
    dependencies : [dep_py, libwrapper_dep],
    install : true,
    subdir : 'pygardenia/wrappers/states',
    link_args : link_args
  )
endforeach

python_sources = [
  '__init__.py',
  'states.pyi',
  'states_control.pyi',
]

py.install_sources(
  python_sources,
  subdir: 'pygardenia/wrappers/states'
)