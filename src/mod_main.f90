module mod_main
    use serde_error, only : error_type
    use mod_model
    use mod_opti_simulation

    implicit none

    type(error_type), allocatable, target :: error
    type(model) :: my_model
    class(simulation), allocatable :: my_sim

!contains

    !subroutine reset_model()
    !    nullify(sim%inputc)
    !    nullify(sim%outputc)
    !end subroutine reset_model
end module mod_main