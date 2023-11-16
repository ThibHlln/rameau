module wrapper_keywords
    use mod_keywords
    use iso_c_binding
    use mod_utils_strings

    character(kind=c_char) :: ylabels2(79 * 101)

contains
    subroutine keywords_init_keywords() bind (c)
        call init_keywords()
    end subroutine
end module