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
module mod_utils_strings
    use iso_c_binding
contains
  
    subroutine copy_string_ctof(stringc,stringf)
      ! utility function to convert c string to fortran string
      character(len=*), intent(out) :: stringf
      character(c_char), intent(in) :: stringc(:)
      integer j
      stringf = ''
      char_loop: do j=1,min(size(stringc),len(stringf))
         if (stringc(j)==c_null_char) exit char_loop
         stringf(j:j) = stringc(j)
      end do char_loop
    end subroutine copy_string_ctof

    subroutine copy_string_ftoc(stringf,stringc)
      ! utility function to convert c string to fortran string
      character(len=*), intent(in) :: stringf
      character(c_char), intent(out) :: stringc(:)
      integer j,n
      n = len_trim(stringf)   
      do j=1,n    
        stringc(j) = stringf(j:j)   
      end do
      stringc(n+1) = c_null_char
    end subroutine copy_string_ftoc
end module
