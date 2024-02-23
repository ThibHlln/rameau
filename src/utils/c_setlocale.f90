module mod_c_interface

    interface
        subroutine c_setlocale() bind(c, name='c_setlocale')
        end subroutine
    end interface

end module