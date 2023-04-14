program main
    use iso_fortran_env, only : stderr => error_unit, stdout => output_unit

    use mod_simulation
    use mod_inputs_control
    use mod_outputs_control
    use mod_opti_control

    use mod_common_record
    use mod_basin_record

    use tomlf

    implicit none

    integer :: ilength
    integer :: ierr = 0

    character(len=1024) :: file_toml
    integer :: iul

    type(input_control) :: inputc
    type(output_control) :: outputc

    type(common_record) :: com
    type(basin_record) :: bas

    type(toml_error), allocatable :: error
    type(toml_context) :: context

    type(simulation) :: sim

    call get_command_argument(1, file_toml, ilength, ierr)
    if (ierr /= 0) then
        error stop
    end if

    ! Done in Fortran
    call com%load(trim(file_toml), context, error)
    call bas%basin_tree%init(com%filenames%tree)
    call bas%basin_tree%config()
    call bas%load(trim(file_toml), context, error)
    call bas%basin_tree%set_ngw_reservoir()
    ! Can also be made in Python

    call inputc%init(com, bas%basin_tree)
    call outputc%init(com%name, rainfall%ntimesteps, bas%basin_tree)

    call sim%init(rainfall, pet, bas%basin_tree)

    ! Optimization
    if (com%opt%maxit > 0) then
        call optimize(sim, com%opt)
    endif

    ! Run
    call sim%run()

    ! Outputs
    open(file="toto.toml", newunit=iul)
    call com%dump(iul)
    call bas%dump_basin(iul, sim%basin_tree)
    close(iul)

    block
        real, allocatable :: na(:)
        allocate(na(bas%basin_tree%nbasin))
        if (allocated(riverobs%data)) then
            print*, rosen%iopti_start, rosen%iopti_end
            na = nash(riverobs%data(rosen%iopti_start:rosen%iopti_end, :), riverflow%data(rosen%iopti_start:rosen%iopti_end, :), -2)
            print*, "river ", na
        endif
        if (allocated(groundwaterobs%data)) then
            na = nash(groundwaterobs%data(rosen%iopti_start:rosen%iopti_end, :), watertable%data(rosen%iopti_start:rosen%iopti_end, :), 9999)
            print*, "groundwater ", na
        endif
    end block

    call outputc%write_outputs(sim%basin_tree)

end program
