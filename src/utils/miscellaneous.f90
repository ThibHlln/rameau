
module mod_miscellaneous
    use datetime_module

    implicit none

contains

    subroutine find_date_pos(date, dates, ipos)
        type(datetime), intent(in) :: date
        type(datetime), intent(in) :: dates(:)
        integer, intent(out) :: ipos

        integer :: i

        ipos = 0

        do i = 1, size(dates)
            if (date == dates(i)) then
                ipos = i
                exit
            endif
        enddo
    end subroutine
end module
