! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! Repeat a static composition without changing a single machine register.
program photometer
  use display
  use controller
  implicit none
  integer,parameter :: sizes(6)=[512,1024,1280,1920,2560,3840],reps=18
  integer i,j,n
  integer(8) rate
  logical ok
  writing=.false.;root='';fx_timing=.true.
  call system_clock(count_rate=rate)
  call start(8)
  print '(a)','scene src_w src_h upload_w upload_h slot base_us blur_us response_us glass_us mean_us max_us history_B total_B'
  do i=1,6
     config(3)=min(5,max(1,i+1));if(i==1)config(3)=1
     call surface(.false.,ok)
     if(.not.ok)error stop 'allocation'
     do j=1,11
        call measure(1,sizes(i),j)
     enddo
  enddo
  config(4:5)=[3,2];call surface(.true.,ok)
  call action(1804);zoom=24;call go_xy(-1000000,13)
  call run_panel
  analysing=.true.;call inspect_pin(1,5);call inspect_pin(4,5)
  do n=1,150
     call run_logic
  enddo
  do j=1,11
     call measure(2,1920,j)
  enddo
contains
  subroutine measure(group,width,slot)
    integer group,width,slot,it,h,w
    integer(8) times(6),begin,a,b,c
    real(8) f
    type(monitor_card) card_test
    w=width;h=w/16*9
    card_test%slot=slot
    if(slot==11)then
       card_test%own=cards(:,3);card_test%own(6)=3
    endif
    call fx_prepare(card_test,w,h,.false.,ok)
    if(.not.ok)error stop 'post processing'
    times=0;fx_cost=0
    do it=-2,reps
       call system_clock(begin)
       call paint
       call system_clock(a)
       if(fx_active)then
          call fx_process((it+3)*16666667_8)
       else
          call magnify
       endif
       call system_clock(b)
       if(it<=0)cycle
       times(1)=times(1)+a-begin
       times(2:4)=times(2:4)+fx_cost(1:3)
       times(5)=times(5)+b-begin;times(6)=max(times(6),b-begin)
    enddo
    f=1.d6/rate
    print '(6(i0,1x),6(f11.2,1x),2(i0,1x))',group,sw,sh,merge(w,rw,fx_active),merge(h,rh,fx_active),slot,&
       times(:5)*f/reps,times(6)*f,fx_history,fx_bytes
  end subroutine
end program
