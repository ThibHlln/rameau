module mod_simulation_settings
    use stdlib_kinds, only: i8 => int64
    use datetime_module
    use mod_spinup_settings
    use serde_error
    use mod_my_date

    implicit none

    integer(i8), private :: ii

    type :: simulation_settings
        character(len=:), allocatable :: name
        type(my_date) :: starting_date
        integer :: istarting_date
        type(spinup_settings) :: spinup_opts
    contains
        procedure :: init  => init_simulation_settings
        procedure :: config_simulation_settings
    end type

contains

    subroutine init_simulation_settings(self, name, starting_date, spin_opts)
        class(simulation_settings), intent(inout) :: self
        character(len=*), intent(in) :: name
        type(my_date), intent(in) :: starting_date
        type(spinup_settings), intent(in) :: spin_opts

        self%name = name
        self%starting_date = starting_date
        self%spinup_opts = spin_opts
    end subroutine

    subroutine config_simulation_settings(self, dates, error)
        class(simulation_settings), intent(inout) :: self
        integer(i8), intent(in) :: dates(:)
        type(error_type), allocatable, intent(out) :: error

        ! Check consistency of starting_date
        if (self%starting_date%date_sec /= huge(ii)) then
            self%istarting_date = findloc(dates, self%starting_date%date_sec, dim=1)
            if (self%istarting_date == 0) then
                call fatal_error( &
                    error, "Starting date not in input dates" &
                )
                return
            endif
        else
            self%istarting_date = 1
            call self%starting_date%init_from_sec(dates(1))
        endif

        ! Init spinup options
        call self%spinup_opts%init( &
            self%istarting_date, &
            dates, error &
        )
        if (allocated(error)) return
    end subroutine
end module