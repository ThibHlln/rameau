module mod_spinup_options
    use datetime_module

    use mod_miscellaneous
    use serde_error

    implicit none

    type :: spinup_options
        integer :: cycles
        type(datetime) :: starting_date
        type(datetime) :: ending_date
        integer :: istarting_date
        integer :: iending_date
    contains
        procedure :: init => init_spinup_options
    end type

contains

    subroutine init_spinup_options( &
        self, sim_istarting_date, dates, error &
    )
        class(spinup_options), intent(inout) :: self
        integer, intent(inout) :: sim_istarting_date
        type(datetime), intent(in) :: dates(:)
        type(error_type), allocatable, intent(out) :: error

        self%istarting_date = 0
        self%iending_date = 0

        if (self%starting_date /= datetime(1900, 1, 1)) then
            if (any(self%starting_date == dates)) then
                call find_date_pos( &
                    self%starting_date, &
                    dates, self%istarting_date &
                )
            else
                call fatal_error( &
                    error, "Spinup starting date not included in simulation dates" &
                )
                return
            endif
        else
            self%starting_date = dates(1)
            self%istarting_date = 1
        endif

        if (self%ending_date /= datetime(1900, 1, 1)) then
            if (any(self%ending_date == dates)) then
                call find_date_pos( &
                    self%ending_date, &
                    dates, self%iending_date &
                )
            else
                call fatal_error( &
                    error, "Spinup ending date not included in simulation dates" &
                )
                return
            endif
        else
            self%iending_date = sim_istarting_date
            self%ending_date = dates(self%iending_date)
        endif

        if (self%iending_date == self%istarting_date) then
            self%cycles = 0
        else if (self%iending_date < self%istarting_date) then
            call fatal_error( &
                error, "Spinup ending date older than spinup starting date" &
            )
            return
        else
            self%iending_date = self%iending_date - 1
        endif
    end subroutine
end module