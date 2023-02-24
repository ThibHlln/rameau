module mod_opti_date
    use datetime_module

    implicit none

    type :: OptiDate
        type(datetime) :: date
        logical :: exist = .false.
    end type

end module mod_opti_date