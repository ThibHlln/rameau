module mod_init_pygardenia
    use iso_c_binding
    use mod_main, only: c_setlocale
    use mod_keywords

    implicit none
  
    public

    interface
        subroutine my_sig_handler() bind(c, name='my_sig_handler')
        end subroutine
    end interface

contains

    subroutine init_pygardenia() bind(c)
        call c_setlocale()
        call init_keywords()
        call signal(2, my_sig_handler)
    end subroutine

end module