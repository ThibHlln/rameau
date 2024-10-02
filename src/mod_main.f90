module mod_main
    use serde_error, only : error_type
    use mod_model
    use mod_opti_simulation

    implicit none

    type(error_type), allocatable, target :: error
    type(model), allocatable :: my_model
    class(simulation), allocatable :: my_sim

contains

    subroutine print_help()

        print '(a)', 'NAME'
        print '(7X, a, /)', 'pygardenia - hydrological modeling software'
        print '(a)', 'SYNOPSYS'
        print '(7X, a, /)', 'pygardenia [OPTION] ... [FILE]'
        print '(a)', 'DESCRIPTION'
        print '(7X, a, /)', 'Run the model corresponding to FILE. &
                      &Invoked without argument print this help.'
        print '(7X, a)', '-h, --help'
        print '(14X, a, /)', 'print usage information and exit'

    end subroutine print_help

end module mod_main