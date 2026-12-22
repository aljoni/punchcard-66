! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! Same scene for each instrument. Output is the actual opaque upload buffer.
program museum
  use display
  use controller
  implicit none
  logical ok
  integer i,j,n,it,s
  type(monitor_card) m
  character(20) arg
  call get_command_argument(1,arg)
  writing=.false.;root=''
  call surface(.false.,ok);call start(8)
  clock60=43
  call gallery('bay')
  if(arg=='quick')stop
  call show_screen(title)
  call gallery('title')
  call open_settings;call gallery('options')
  call settings_action(1605)
  call gallery('lab')
  lab_page=4;lab_row=2;lab_pattern=.true.;lab_split=50
  call gallery('chart')
  call settings_action(1602)
  call start(1)
  call key_event(kr,.true.,.false.,1000000000_8)
  do it=1,28
     call step_game(1000000000_8+it*16666667_8)
  enddo
  call gallery('reset')
  call key_event(kr,.false.,.false.,1470000000_8)
  call action(works);call action(1301);call solution
  do it=1,112
     call step_game
  enddo
  call gallery('logic');call exit_custom
  call action(1801);call gallery('design')
  do it=1,2
     call action(1800+it);call start_custom(workbench,.false.)
     do j=1,275
        call advance(index(alphabet,sheet%computer%keys(j:j))-1,s)
     enddo
     call gallery(merge('night ','ascent',it==1))
     call exit_custom
  enddo
  call action(1208);call gallery('board');call action(run_test)
  do j=1,230
     call step_game
  enddo
  call gallery('binary')
  call action(sim_edit);call action(1804)
  config(4:5)=[3,2];call surface(.true.,ok)
  zoom=24;call go_xy(-1000000,13);call run_panel
  analysing=.true.;call inspect_pin(1,5);call inspect_pin(4,5);call inspect_pin(4,6)
  do j=1,150
     call run_logic
  enddo
  call gallery('district')
  call action(sim_edit)
  config=default_screen;call surface(.false.,ok)
  call action(1210);zoom=24;call go_xy(22,8);call action(run_test)
  do j=1,315
     call step_game
  enddo
  call gallery('hex')
  call action(sim_edit)
  if(arg=='still')stop
  do i=1,11
     call select_set
     call start(1);call play_demo
     call fx_prepare(m,1024,576,.false.,ok)
     if(.not.ok)error stop 'motion'
     open(20,file='build/motion'//two(i)//'.bgr0',access='stream',form='unformatted',status='replace')
     do j=1,180
        clock60=j;call demo_tick;call paint
        call fx_process(16666667_8*j)
        if(mod(j,3)==0)call frame_out(20)
     enddo
     close(20)
     call stop_demo
  enddo
  call show_screen(title);call open_settings;call settings_action(1605)
  open(20,file='build/lab.bgr0',access='stream',form='unformatted',status='replace')
  do j=1,288
     clock60=j;i=merge(3,6,j<=144)
     call select_set
     lab_split=50+nint(43*sin(j*6.283185/144))
     call fx_prepare(m,1024,576,.true.,ok)
     call paint;call fx_process(16666667_8*j)
     if(mod(j,3)==0)call frame_out(20)
  enddo
  close(20)
  call fx_release
contains
  subroutine select_set
    m%slot=i
    if(i==11)then
       m%own=cards(:,4);m%own(1)=8;m%own(16)=7
    endif
    if(lab_open)fx_trial%area(lab_area)=m
  end subroutine
  subroutine frame_out(unit)
    integer unit,r
    if(fx_active)then
       write(unit)fx_pixels
    else if(sw==1024)then
       write(unit)pic
    else
       do r=0,575
          write(unit)(pic(n/2,r/2),n=0,1023)
       enddo
    endif
  end subroutine
  subroutine gallery(name)
    character(*) name
    do i=1,11
       call select_set;call cut_video
       if(settings_open.and..not.lab_open)m%slot=1
       call fx_prepare(m,1024,576,lab_open,ok)
       if(.not.ok)error stop 'monitor'
       call paint;call fx_process(0_8)
       open(19,file='build/'//trim(name)//two(i)//'.raw',access='stream',form='unformatted',status='replace')
       call frame_out(19)
       close(19)
    enddo
  end subroutine
end program
