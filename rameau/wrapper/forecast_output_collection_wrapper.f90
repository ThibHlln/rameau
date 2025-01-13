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

module wrapper_output_collection
    use iso_c_binding

    use mod_forecast_output_collection
    use mod_metrics
    use mod_member

contains
    subroutine forecast_output_collection_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr
        type(forecast_output_collection), pointer :: t
        allocate(t)
        ptr = c_loc(t)
    end subroutine
  
    subroutine forecast_output_collection_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(forecast_output_collection), pointer :: t
        call c_f_pointer(ptr, t)
        deallocate(t)
    end subroutine

    subroutine forecast_output_collection_get_dates_size(ptr, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d
        type(forecast_output_collection), pointer :: t
        integer :: ds(1)
        call c_f_pointer(ptr, t)
        if (allocated(t%dates)) then
            ds = shape(t%dates)
            d = ds(1)
        else
            d = 0
        endif
    end subroutine

    subroutine forecast_output_collection_get_dates(ptr, ptr1, d) bind(C)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        type(c_ptr), intent(out), target :: ptr1(d)

        integer :: i
        type(forecast_output_collection), pointer :: t
        type(datetime), pointer :: t1(:)

        call c_f_pointer(ptr, t)
        if (allocated(t%dates)) then
            t1(1:d) => t%dates(:)
            do i = 1, d
                ptr1(i) = c_loc(t1(i))
            enddo
        endif
    end subroutine

    subroutine forecast_output_collection_get_variable_size(ptr, i, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: i
        integer(c_int), intent(out) :: d
        type(forecast_output_collection), pointer :: t
        integer :: ds(1)
        call c_f_pointer(ptr, t)

        select case (i)
            case(0)
                if (allocated(t%riverflow)) then
                    ds = shape(t%riverflow)
                    d = ds(1)
                else
                    d = 0
                endif
            case(1)
                if (allocated(t%watertable)) then
                    ds = shape(t%watertable)
                    d = ds(1)
                else
                    d = 0
                endif
        end select

    end subroutine

    subroutine forecast_output_collection_get_variable(ptr, ptr1, i, d) bind(C)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: i, d
        type(c_ptr), intent(out), target :: ptr1(d)

        integer :: j
        type(forecast_output_collection), pointer :: t
        type(member), pointer :: t1(:)

        call c_f_pointer(ptr, t)

        select case (i)
            case(0)
                if (allocated(t%riverflow)) then
                    t1(1:d) => t%riverflow(:)
                    do j = 1, d
                        ptr1(j) = c_loc(t1(j))
                    enddo
                endif
            case(1)
                if (allocated(t%watertable)) then
                    t1(1:d) => t%watertable(:)
                    do j = 1, d
                        ptr1(j) = c_loc(t1(j))
                    enddo
                endif
        end select

    end subroutine

end module