module mod_simulation_options
    use datetime_module
    use mod_spinup_options
    use serde_error

    implicit none

    type :: simulation_options
        character(len=:), allocatable :: name
        type(datetime) :: starting_date
        integer :: istarting_date
        type(spinup_options) :: spinup_opts
    contains
        procedure :: init  => init_simulation_options
    end type

contains

    subroutine init_simulation_options(self, name, starting_date, spin_opts, dates, error)
        class(simulation_options), intent(inout) :: self
        character(len=*), intent(in) :: name
        type(datetime), intent(in) :: starting_date
        type(spinup_options), intent(in) :: spin_opts
        type(datetime), intent(in) :: dates(:)
        type(error_type), allocatable, intent(out) :: error

        self%name = name
        self%starting_date = starting_date
        self%spinup_opts = spin_opts

        ! Check consistency of starting_date
        if (self%starting_date /= datetime(1900, 1, 1, 0, 0, 0)) then
            if (.not. any(self%starting_date == dates)) then
                call fatal_error( &
                    error, "Starting date not in input dates" &
                )
                return
            endif
            call find_date_pos( &
                self%starting_date, dates, &
                self%istarting_date &
            )
        else
            self%istarting_date = 1
            self%starting_date = dates(1)
        endif

        ! Init spinup options
        call self%spinup_opts%init( &
            self%istarting_date, &
            dates, error &
        )
        if (allocated(error)) return
    end subroutine
end module