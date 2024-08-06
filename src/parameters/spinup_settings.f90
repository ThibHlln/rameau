module mod_spinup_settings
    use stdlib_kinds, only: i8 => int64
    use mod_my_date
    use serde_error

    implicit none

    type :: spinup_settings
        integer :: cycles
        type(my_date) :: starting_date
        type(my_date) :: ending_date
        integer :: istarting_date
        integer :: iending_date
    contains
        procedure :: init => init_spinup_settings
    end type

contains

    subroutine init_spinup_settings( &
        self, sim_istarting_date, dates, error &
    )
        class(spinup_settings), intent(inout) :: self
        integer, intent(inout) :: sim_istarting_date
        integer(i8), intent(in) :: dates(:)
        type(error_type), allocatable, intent(out) :: error

        integer(i8) :: i

        if (self%cycles > 0) then
            if (self%starting_date%date_sec /= huge(i)) then
                self%istarting_date = findloc(dates, self%starting_date%date_sec, dim=1)
                if (self%istarting_date == 0) then
                    call fatal_error( &
                        error, "Spinup starting date not included in simulation dates" &
                    )
                    return
                endif
            else
                call self%starting_date%init_from_sec(dates(1))
                self%istarting_date = 1
            endif

            if (self%ending_date%date_sec /= huge(i)) then
                self%iending_date = findloc(dates, self%ending_date%date_sec, dim=1)
                if (self%iending_date == 0) then
                    call fatal_error( &
                        error, "Spinup ending date not included in simulation dates" &
                    )
                    return
                endif
            else
                self%iending_date = sim_istarting_date - 1
                if (self%iending_date > 0) then
                    call self%ending_date%init_from_sec(dates(self%iending_date))
                endif
            endif

            if (self%iending_date == 0) then
                self%cycles = 0
            else if (self%iending_date < self%istarting_date) then
                call fatal_error( &
                    error, "Spinup ending date older than spinup starting date" &
                )
                return
            endif
        endif
    end subroutine
end module