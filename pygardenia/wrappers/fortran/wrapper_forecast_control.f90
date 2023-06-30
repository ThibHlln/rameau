module wrapper_forecast_control
    use iso_c_binding

    use mod_forecast_control, only: outputcf

contains
    subroutine forecast_control_get_outputcf(ptr) bind(c)
        type(c_ptr), intent(out), target :: ptr
        ptr = c_loc(outputcf)
    end subroutine
end module wrapper_forecast_control