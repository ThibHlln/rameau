module mod_forecast_output_control
    use datetime_module
    use mod_member
    use mod_tree

    implicit none

    type :: forecast_output_control
        type(datetime), allocatable :: dates(:)
        type(member), allocatable :: riverflow(:)
        type(member), allocatable :: watertable(:)
    contains
        procedure :: write_riverflow_members
        procedure :: write_watertable_members
        procedure, private :: write_members
    end type

contains

    subroutine write_riverflow_members(self, dir, basin_tree, years)
        class(forecast_output_control), intent(inout) :: self
        character(len=*), intent(in) :: dir
        type(tree), intent(in) :: basin_tree
        integer, intent(in) :: years(:)

        call self%write_members( &
            dir, "riverflow", self%riverflow, basin_tree, years &
        )
    end subroutine

    subroutine write_watertable_members(self, dir, basin_tree, years)
        class(forecast_output_control), intent(inout) :: self
        character(len=*), intent(in) :: dir
        type(tree), intent(in) :: basin_tree
        integer, intent(in) :: years(:)

        call self%write_members( &
            dir, "watertable", self%watertable, basin_tree, years &
        )
    end subroutine

    subroutine write_members(self, dir, name, members, basin_tree, years)
        class(forecast_output_control), intent(inout) :: self
        character(len=*), intent(in) :: dir
        character(len=*), intent(in) :: name
        type(member), intent(in) :: members(:)
        type(tree), intent(in) :: basin_tree
        integer, intent(in) :: years(:)

        integer :: i, j, k
        integer :: iul, ierr
        character(len=1000) :: label
        character(len=32) :: fmt

        do i = 1, basin_tree%nbasin
            write(label, "(A, I0, A)") trim(dir)//"/"//trim(name)//"_basin_", &
                basin_tree%basins(i)%id_basin, ".csv"

            open(action='write', file=trim(label), iostat=ierr, newunit=iul)

            ! Header
            if (size(years) == 1) then
                write(fmt, '("(A19,", A, " I15)")') '";"'
            else
                write(fmt, '("(A19,", A, I0, "(I15, ", A, "), I15)")') &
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
                write(iul, trim(fmt)) self%dates(j)%strftime("%FT%H:%M:%S"), &
                    [(members(k)%data(j, i), k=1,size(members))]
            enddo
            
            close(iul)
        enddo
    end subroutine write_members
end module