! Copyright 2025, BRGM
! 
! This file is part of Rameau.
! 
! Rameau is free software: you can redistribute it and/or modify it under the
! terms of the GNU General Public License as published by the Free Software
! Foundation, either version 3 of the License, or (at your option) any later
! version.
! 
! Rameau is distributed in the hope that it will be useful, but WITHOUT ANY
! WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A
! PARTICULAR PURPOSE. See the GNU General Public License for more details.
! 
! You should have received a copy of the GNU General Public License along with
! Rameau. If not, see <https://www.gnu.org/licenses/>.
!
module mod_spinup_settings
    use stdlib_kinds, only: i8 => int64
    use mod_my_date
    use tomlf_error, only : toml_error, make_error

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
        type(toml_error), allocatable, intent(out) :: error

        integer(i8) :: i

        if (self%cycles > 0) then
            if (self%starting_date%date_sec /= huge(i)) then
                self%istarting_date = findloc(dates, self%starting_date%date_sec, dim=1)
                if (self%istarting_date == 0) then
                    call make_error( &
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
                    call make_error( &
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
                call make_error( &
                    error, "Spinup ending date older than spinup starting date" &
                )
                return
            endif
        endif
    end subroutine
end module