! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! Use -DOPERATOR from v1.6 onwards. See docs/PERFORMANCE.md.
program sample
#ifdef OPERATOR
  use operator_station
#else
  use controller
  use display
#endif
  implicit none
  integer i,j
  integer(8) hz,stamp,finish
  logical ok
  writing=.false.;root=''
  call surface(.false.,ok)
  call system_clock(count_rate=hz)
#ifdef OPERATOR
  call station_start(.true.)
#endif
  call start(1)
  call run('platform',500)
  call action(1804)
  call run_panel
  call run('clock district',220)
  call action(sim_edit);call action(1911)
  call open_stock;call paper_action(3)
  call run('paper',450)
  call close_stock
  call open_settings;call settings_action(1605)
  call run('display lab',280)
contains
  subroutine run(name,n)
    character(*) name
    integer n
    do i=0,3
       call system_clock(stamp)
       do j=1,n
#ifdef OPERATOR
          call station_tick(j*16666667_8)
          call paint_station
#else
          call step_game(j*16666667_8)
          call paint
#endif
       enddo
       call system_clock(finish)
       if(i>0)print '(a,1x,i0,1x,f12.2)',name,i,1.d6*(finish-stamp)/hz/n
    enddo
  end subroutine
end program
