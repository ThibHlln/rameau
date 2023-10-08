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
