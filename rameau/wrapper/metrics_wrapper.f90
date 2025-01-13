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
module wrapper_metrics
    use iso_c_binding
    use mod_metrics

contains
    subroutine metrics_groundwater_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr
        type(metrics_groundwater), pointer :: t
        allocate(t)
        ptr = c_loc(t)
    end subroutine
  
    subroutine metrics_groundwater_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(metrics_groundwater), pointer :: t
        call c_f_pointer(ptr, t)
        deallocate(t)
    end subroutine

    subroutine metrics_groundwater_get_nse(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val
        type(metrics_groundwater), pointer :: t
        call c_f_pointer(ptr, t)
        val = t%nse
    end subroutine

    subroutine metrics_groundwater_set_nse(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val
        type(metrics_groundwater), pointer :: t
        call c_f_pointer(ptr, t)
        t%nse = val
    end subroutine

    subroutine metrics_riverflow_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr
        type(metrics_riverflow), pointer :: t
        allocate(t)
        ptr = c_loc(t)
    end subroutine
  
    subroutine metrics_riverflow_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(metrics_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        deallocate(t)
    end subroutine

    subroutine metrics_riverflow_get_nse(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val
        type(metrics_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        val = t%nse
    end subroutine

    subroutine metrics_riverflow_set_nse(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val
        type(metrics_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        t%nse = val
    end subroutine

    subroutine metrics_riverflow_get_kge(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val
        type(metrics_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        val = t%kge
    end subroutine

    subroutine metrics_riverflow_set_kge(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val
        type(metrics_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        t%kge = val
    end subroutine

    subroutine metrics_riverflow_get_kge_2012(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val
        type(metrics_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        val = t%kge_2012
    end subroutine

    subroutine metrics_riverflow_set_kge_2012(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val
        type(metrics_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        t%kge_2012 = val
    end subroutine

    subroutine metrics_riverflow_get_nse_sqrt(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val
        type(metrics_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        val = t%nse_sqrt
    end subroutine

    subroutine metrics_riverflow_set_nse_sqrt(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val
        type(metrics_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        t%nse_sqrt = val
    end subroutine

    subroutine metrics_riverflow_get_kge_sqrt(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val
        type(metrics_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        val = t%kge_sqrt
    end subroutine

    subroutine metrics_riverflow_set_kge_sqrt(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val
        type(metrics_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        t%kge_sqrt = val
    end subroutine

    subroutine metrics_riverflow_get_kge_2012_sqrt(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val
        type(metrics_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        val = t%kge_2012_sqrt
    end subroutine

    subroutine metrics_riverflow_set_kge_2012_sqrt(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val
        type(metrics_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        t%kge_2012_sqrt = val
    end subroutine

    subroutine metrics_riverflow_get_ratio(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val
        type(metrics_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        val = t%ratio
    end subroutine

    subroutine metrics_riverflow_get_nse_log(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val
        type(metrics_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        val = t%nse_log
    end subroutine

    subroutine metrics_riverflow_set_nse_log(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val
        type(metrics_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        t%nse_log = val
    end subroutine

    subroutine metrics_riverflow_get_kge_log(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val
        type(metrics_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        val = t%kge_log
    end subroutine

    subroutine metrics_riverflow_set_kge_log(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val
        type(metrics_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        t%kge_log = val
    end subroutine

    subroutine metrics_riverflow_get_kge_2012_log(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val
        type(metrics_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        val = t%kge_2012_log
    end subroutine

    subroutine metrics_riverflow_set_kge_2012_log(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val
        type(metrics_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        t%kge_2012_log = val
    end subroutine

    subroutine metrics_riverflow_set_ratio(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val
        type(metrics_riverflow), pointer :: t
        call c_f_pointer(ptr, t)
        t%ratio = val
    end subroutine

end module wrapper_metrics