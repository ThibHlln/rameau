module mod_main
    use serde_error, only : error_type
    use mod_model
    use mod_opti_simulation

    implicit none

    type(error_type), allocatable, target :: error
    type(model) :: my_model
    class(simulation), allocatable :: my_sim

    interface
        subroutine c_setlocale() bind(c, name='c_setlocale')
        end subroutine
    end interface
end module mod_main