module mod_output_format
    type :: output_format
        logical :: budget = .false.
        logical :: criteria = .true.
        logical :: parameters = .true.
        logical :: toml = .true.
    end type
end module mod_output_format