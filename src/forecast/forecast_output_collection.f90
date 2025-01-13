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
module mod_forecast_output_collection
    use datetime_module
    use mod_member
    use mod_tree
    use mod_my_date

    implicit none

    type :: forecast_output_collection
        type(datetime), allocatable :: dates(:)
        type(member), allocatable :: riverflow(:)
        type(member), allocatable :: watertable(:)
    contains
        procedure :: init => init_forecast_output_collection
        procedure :: write_riverflow_members
        procedure :: write_watertable_members
        procedure, private :: write_members
    end type

contains

    subroutine init_forecast_output_collection(self, ntimestep, nwatershed, nmembers, dates)
        class(forecast_output_collection), intent(inout) :: self
        integer, intent(in) :: ntimestep
        integer, intent(in) :: nwatershed
        integer, intent(in) :: nmembers
        type(datetime), intent(in) :: dates(:)

        integer :: i

        if (allocated(self%dates)) deallocate(self%dates)
        allocate(self%dates(size(dates)))
        self%dates = dates

        if (allocated(self%riverflow)) deallocate(self%riverflow)
        allocate(self%riverflow(nmembers))
        if (allocated(self%watertable)) deallocate(self%watertable)
        allocate(self%watertable(nmembers))

        do i = 1, nmembers
            call self%riverflow(i)%init(ntimestep, nwatershed)
            call self%watertable(i)%init(ntimestep, nwatershed)
        enddo
    end subroutine

    subroutine write_riverflow_members(self, dir, watershed_tree, years)
        class(forecast_output_collection), intent(inout) :: self
        character(len=*), intent(in) :: dir
        type(tree), intent(in) :: watershed_tree
        character(len=15), intent(in) :: years(:)

        call self%write_members( &
            dir, "riverflow", self%riverflow, watershed_tree, years &
        )
    end subroutine

    subroutine write_watertable_members(self, dir, watershed_tree, years)
        class(forecast_output_collection), intent(inout) :: self
        character(len=*), intent(in) :: dir
        type(tree), intent(in) :: watershed_tree
        character(len=15), intent(in) :: years(:)

        call self%write_members( &
            dir, "watertable", self%watertable, watershed_tree, years &
        )
    end subroutine

    subroutine write_members(self, dir, name, members, watershed_tree, years)
        class(forecast_output_collection), intent(inout) :: self
        character(len=*), intent(in) :: dir
        character(len=*), intent(in) :: name
        type(member), intent(in) :: members(:)
        type(tree), intent(in) :: watershed_tree
        character(len=15), intent(in) :: years(:)

        integer :: i, j, k
        integer :: iul, ierr
        character(len=1000) :: label
        character(len=32) :: fmt

        do i = 1, watershed_tree%nwatershed
            write(label, "(A, I0, A)") trim(dir)//"/"//trim(name)//"_watershed_", &
                watershed_tree%watersheds(i)%id_watershed, ".csv"

            open(action='write', file=trim(label), iostat=ierr, newunit=iul)

            ! Header
            if (size(years) == 1) then
                write(fmt, '("(A19,", A, " A15)")') '";"'
            else
                write(fmt, '("(A19,", A, I0, "(A15, ", A, "), A15)")') &
                    '";"', size(years) - 1, '";"'
            endif
            write(iul, trim(fmt)) "Date", years

            ! Data
            if (size(years) == 1) then
                write(fmt, '("(A,", A, " F15.5)")') '";"'
            else
                write(fmt, '("(A, ", A, I0, "(F15.5, ", A, "), F15.5)")') &
                    '";"', size(years) - 1, '";"'
            endif

            do j = 1, size(members(1)%data, dim=1)
                write(iul, trim(fmt)) self%dates(j)%strftime("%F %H:%M:%S"), &
                    [(members(k)%data(j, i), k=1,size(members))]
            enddo
            
            close(iul)
        enddo
    end subroutine write_members
end module