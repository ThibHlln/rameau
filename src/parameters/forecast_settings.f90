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
module mod_forecast_settings
    use mod_files
    use mod_forecast_quantiles
    use mod_input_format
    use mod_my_date
    use mod_my_timedelta
    use tomlf_error, only : toml_error, make_error

    implicit none

    integer(i8), private :: ii

    type :: forecast_settings
        logical :: forecast
        type(my_date) :: emission_date
        type(my_date) :: pumping_date
        type(my_timedelta) :: scope
        integer, allocatable :: year_members(:)
        character(len=:), allocatable :: correction
        logical :: quantiles_output = .false.
        integer, allocatable :: quantiles(:)
        logical :: norain = .false.
        integer :: iemission
        integer :: ntimestep
        type(forecast_quantiles) :: fcast_quantiles
        type(my_date), allocatable :: dates(:)
        integer :: millisecond
        integer :: second
        integer :: minute
        integer :: hour
        integer :: day
        integer :: month
        integer :: emit_year
    contains
        procedure :: init
        procedure, private :: set_iemission
        procedure, private :: set_year_members
        procedure, private :: check_scope
        procedure, private :: set_dates
    end type

contains

    subroutine init(self, dates, deltat, error)
        class(forecast_settings), intent(inout) :: self
        type(my_date), intent(in) :: dates(:)
        integer, intent(in) :: deltat
        type(toml_error), allocatable, intent(out) :: error

        ! Init emmission date
        if (self%emission_date%date_sec == huge(ii)) then
            call self%emission_date%init_from_sec( &
                dates(size(dates))%date_sec &
            )
        endif

        ! Init iemission
        call self%set_iemission(dates%date_sec, error)
        if (allocated(error)) return

        ! Init year members
        call self%set_year_members(dates, error)
        if (allocated(error)) return

        ! Check scope
        call self%check_scope(dates%date_sec, error)
        if (allocated(error)) return

        ! Init forecast dates
        call self%set_dates(deltat)

        ! Init quantiles
        if (self%quantiles_output) then
            call self%fcast_quantiles%init( &
                self%quantiles, size(self%year_members) &
            )
        endif

    end subroutine

    subroutine set_iemission(self, dates, error)
        class(forecast_settings), intent(inout) :: self
        integer(i8), intent(in) :: dates(:)
        type(toml_error), allocatable, intent(out) :: error

        self%millisecond = self%emission_date%date%getMillisecond()
        self%second = self%emission_date%date%getSecond()
        self%minute = self%emission_date%date%getMinute()
        self%hour = self%emission_date%date%getHour()
        self%day = self%emission_date%date%getDay()
        self%month = self%emission_date%date%getMonth()
        self%emit_year = self%emission_date%date%getYear()

        ! Find iemssion
        self%iemission = findloc(dates, self%emission_date%date_sec, dim=1)
        if (self%iemission == 0) then
            call make_error( &
                error, &
                "Emission date not available in meteorological dates" &
            )
            return
        endif
    end subroutine

    subroutine set_year_members(self, dates, error)
        class(forecast_settings), intent(inout) :: self
        type(my_date), intent(in) :: dates(:)
        type(toml_error), allocatable, intent(out) :: error

        type(my_date) :: start_date
        type(datetime) :: date
        integer :: year, day
        integer :: year_first
        integer :: year_last
        integer :: nyears
        integer :: i, j
        integer(i8) :: end_sec

        associate(years => dates%date%getYear())

        if (.not. allocated(self%year_members)) then
            year_first = minval(years)
            year_last = maxval(years)
            if (isLeapYear(self%emit_year) .and. &
                (self%month == 2) .and. (self%day == 29)) then
                day = 28
            else
                day = self%day
            endif
            date = datetime(year=year_last, month=self%month, day=self%day,&
                hour=self%hour, minute=self%minute, second=self%second, &
                millisecond=self%millisecond)
            call start_date%init(date)
            end_sec = start_date%date_sec + int(self%scope%delta_sec, i8)
            if (.not. (any(dates%date_sec == start_date%date_sec) .and. &
                any(dates%date_sec == end_sec))) then
                nyears = year_last - year_first
            else
                nyears = year_last - year_first + 1
            endif
            j = 0
            do i = 1, nyears
                year = year_first + (i - 1)
                if (findloc(years, year, dim=1) /= 0) then
                    j = j + 1
                endif
            enddo
            allocate(self%year_members(j))
            j = 1
            do i = 1, nyears
                year = year_first + (i - 1)
                if (findloc(years, year, dim=1) /= 0) then
                    self%year_members(j) = year
                    j = j + 1
                endif
            enddo
        endif
        end associate

        if (size(self%year_members) == 0) then
            call make_error( &
                error, "No year members defined." &
            )
            return
        endif
    end subroutine

    subroutine check_scope(self, dates, error)
        ! Check if the forecast scope of the data field is part of the 
        ! forecast ensemble members.
        class(forecast_settings), intent(inout) :: self
        integer(i8), intent(in) :: dates(:)
        type(toml_error), allocatable, intent(out) :: error

        integer :: i
        integer :: year
        type(datetime) :: date
        type(my_date) :: start_date
        integer(i8) :: end_sec
        integer :: day

        ! Check the scope availability in data
        do i = 1, size(self%year_members)
            year = self%year_members(i)
            if (isLeapYear(self%emit_year) .and. &
                (self%month == 2) .and. (self%day == 29)) then
                day = 28
            else
                day = self%day
            endif
            date = datetime(year=year, month=self%month, day=day,&
                hour=self%hour, minute=self%minute, second=self%second, &
                millisecond=self%millisecond)
            call start_date%init(date)
            end_sec = start_date%date_sec + int(self%scope%delta_sec, i8)
            if ((start_date%date_sec < dates(1)) .and. (end_sec > dates(size(dates)))) then
                call make_error(error, "Forecast scope outside of the&
                    & forecast ensemble members.")
                return
            endif
        enddo
    end subroutine 

    subroutine set_dates(self, deltat)
        class(forecast_settings), intent(inout) :: self
        integer, intent(in) :: deltat

        integer :: i

        self%ntimestep = floor(real(self%scope%delta_sec) / real(deltat))

        if (allocated(self%dates)) deallocate(self%dates)
        allocate(self%dates(self%ntimestep + 1))
        call self%dates(1)%init_from_sec(self%emission_date%date_sec)
        do i = 1, self%ntimestep
            call self%dates(i + 1)%init_from_sec(self%dates(i)%date_sec + int(deltat, i8))
        end do
    end subroutine
end module