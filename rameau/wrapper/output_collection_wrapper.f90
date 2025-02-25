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
module wrapper_outputs_control
    use iso_c_binding

    use datetime_module

    use mod_output
    use mod_output_collection
    use mod_states_collection
    use mod_metrics

contains
    subroutine output_collection_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr
        type(output_collection), pointer :: t
        allocate(t)
        ptr = c_loc(t)
    end subroutine
  
    subroutine output_collection_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(output_collection), pointer :: t
        call c_f_pointer(ptr, t)
        deallocate(t)
    end subroutine

    subroutine output_collection_get_dates_size(ptr, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d
        type(output_collection), pointer :: t
        integer :: ds(1)
        call c_f_pointer(ptr, t)
        if (allocated(t%dates)) then
            ds = shape(t%dates)
            d = ds(1)
        else
            d = 0
        endif
    end subroutine

    subroutine output_collection_get_dates(ptr, ptr1, d) bind(C)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        type(c_ptr), intent(out), target :: ptr1(d)

        integer :: i
        type(output_collection), pointer :: t
        type(datetime), pointer :: t1(:)

        call c_f_pointer(ptr, t)
        if (allocated(t%dates)) then
            t1(1:d) => t%dates(:)
            do i = 1, d
                ptr1(i) = c_loc(t1(i))
            enddo
        endif
    end subroutine

    subroutine output_collection_get_metrics_gw(ptr, ptr1, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        type(c_ptr), intent(out), target :: ptr1(d)

        integer :: i
        type(output_collection), pointer :: t
        type(metrics_groundwater), pointer :: t1(:)

        call c_f_pointer(ptr, t)
        if (allocated(t%metrics_gw)) then
            t1(1:d) => t%metrics_gw(:)
            do i = 1, d
                ptr1(i) = c_loc(t1(i))
            enddo
        endif
    end subroutine
    
    subroutine output_collection_get_metrics_gw_size(ptr, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d
        type(output_collection), pointer :: t
        integer :: ds(1)
        call c_f_pointer(ptr, t)
        if (allocated(t%metrics_gw)) then
            ds = shape(t%metrics_gw)
            d = ds(1)
        else
            d = 0
        endif
    end subroutine

    subroutine output_collection_get_metrics_riv(ptr, ptr1, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        type(c_ptr), intent(out), target :: ptr1(d)
        integer :: i
        type(output_collection), pointer :: t
        type(metrics_riverflow), pointer :: t1(:)
        call c_f_pointer(ptr, t)
        if (allocated(t%metrics_river)) then
            t1(1:d) => t%metrics_river(:)
            do i = 1, d
                ptr1(i) = c_loc(t1(i))
            enddo
        endif
    end subroutine
    
    subroutine output_collection_get_metrics_riv_size(ptr, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d
        type(output_collection), pointer :: t
        integer :: ds(1)
        call c_f_pointer(ptr, t)
        if (allocated(t%metrics_river)) then
            ds = shape(t%metrics_river)
            d = ds(1)
        else
            d = 0
        endif
    end subroutine

    subroutine output_collection_get_metrics_opti_gw(ptr, ptr1, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        type(c_ptr), intent(out), target :: ptr1(d)

        integer :: i
        type(output_collection), pointer :: t
        type(metrics_groundwater), pointer :: t1(:)

        call c_f_pointer(ptr, t)
        if (allocated(t%metrics_opti_gw)) then
            t1(1:d) => t%metrics_opti_gw(:)
            do i = 1, d
                ptr1(i) = c_loc(t1(i))
            enddo
        endif
    end subroutine
    
    subroutine output_collection_get_metrics_opti_gw_size(ptr, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d
        type(output_collection), pointer :: t
        integer :: ds(1)
        call c_f_pointer(ptr, t)
        if (allocated(t%metrics_opti_gw)) then
            ds = shape(t%metrics_opti_gw)
            d = ds(1)
        else
            d = 0
        endif
    end subroutine

    subroutine output_collection_get_metrics_opti_riv(ptr, ptr1, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        type(c_ptr), intent(out), target :: ptr1(d)
        integer :: i
        type(output_collection), pointer :: t
        type(metrics_riverflow), pointer :: t1(:)
        call c_f_pointer(ptr, t)
        if (allocated(t%metrics_opti_river)) then
            t1(1:d) => t%metrics_opti_river(:)
            do i = 1, d
                ptr1(i) = c_loc(t1(i))
            enddo
        endif
    end subroutine
    
    subroutine output_collection_get_metrics_opti_riv_size(ptr, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d
        type(output_collection), pointer :: t
        integer :: ds(1)
        call c_f_pointer(ptr, t)
        if (allocated(t%metrics_opti_river)) then
            ds = shape(t%metrics_opti_river)
            d = ds(1)
        else
            d = 0
        endif
    end subroutine

    subroutine output_collection_get_variable(ptr, ptr1, i, k) bind(C)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: i, k
        type(c_ptr), intent(out), target :: ptr1
        type(output_collection), pointer :: t
        type(output), pointer :: t1
        call c_f_pointer(ptr, t)

        t1 => null()

        select case (i)
            case(0)
                t1 => t%riverflow
            case(1)
                t1 => t%watertable
            case(2)
                t1 => t%rainfall
            case(3)    
                t1 => t%snow
            case(4)
                t1 => t%pet
            case(5)
                t1 => t%upet
            case(6)
                t1 => t%aet
            case(7)
                t1 => t%total_runoff
            case(8)
                t1 => t%h_snow
            case(9)
                t1 => t%r_snow
            case(10)
                t1 => t%h_thorn
            case(11)
                t1 => t%h_prog
            case(12)
                t1 => t%runoff
            case(13)
                t1 => t%runoff_overflow
            case(14)
                t1 => t%seepage
            case(15)
                t1 => t%h_soil
            case(16)
                t1 => t%baseflow(k)
            case(17)
                t1 => t%drainage(k)
            case(18)
                t1 => t%exchanges_flow(k)
            case(19)
                t1 => t%gw_overflow(k)
            case(20)
                t1 => t%gw_state(k)
            case(21)
                t1 => t%riverflow_local
            case(22)
                t1 => t%riverpump_deficit
        end select

        ptr1 = c_loc(t1)
    end subroutine

    subroutine output_collection_get_final_states(ptr, ptr1) bind(C)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out), target :: ptr1
        type(output_collection), pointer :: t
        type(states_collection), pointer :: t1
        call c_f_pointer(ptr, t)
        t1 => t%final_states
        ptr1 = c_loc(t1)
    end subroutine
end module wrapper_outputs_control