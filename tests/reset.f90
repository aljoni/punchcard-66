! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! Drive the window input path with synthetic monotonic timestamps. No sleeps.
program reset_checks
  use controller
  use display
  implicit none
  integer checks,i,prior,banked,original
  integer(8),parameter :: ms=1000000_8
  integer(8) base
  logical ok
  writing=.false.;root='';checks=0;base=700000000000_8
  call start(1)
  call step_game
  call press
  call release(30)
  call step_game(base+ms*900)
  call require(ticks==2.and.reset_percent==0,'tap batched before next tick')
  call press
  call step_game(base+375*ms);call paint
  call require(reset_percent==50.and.pic(141,273)==orange.and.pic(350,273)==slate,'half full')
  call release(749)
  call step_game(base+800*ms)
  call require(ticks==4.and.reset_percent==0,'release at 749 ms')
  call press
  call step_game(base+749999999_8)
  call require(ticks==5.and.reset_percent>95,'one nanosecond early')
  call step_game(base+750*ms)
  call require(ticks==0.and.available==0.and.elapsed==0.and.reset_percent==0,'exact threshold')
  do i=1,100
     call key_event(kr,.true.,.true.,base+(750+20*i)*ms)
     call step_game(base+(750+20*i)*ms)
  enddo
  call require(ticks==100.and.reset_percent==0,'auto-repeat and uninterrupted hold')
  call release(2800)
  call press
  call release(750)
  call step_game(base+765*ms)
  call require(ticks==0,'release just before next frame')
  call press
  call step_game(base+600*ms)
  call release(660);call press
  call step_game(base+150*ms)
  call require(ticks==2.and.reset_percent<25,'separate presses never accumulate')
  hit(esc)=.true.;call step_game(base+750*ms)
  call require(view==paused.and.reset_percent==0,'pause has priority')
  hit(esc)=.true.;call step_game(base+790*ms)
  call step_game(base+2000*ms)
  call require(ticks==3.and.view==running,'resume still held')
  call release(2100)
  call press
  call step_game(base+500*ms)
  call focus_pause
  call require(view==paused.and.reset_start<0.and..not.held(kr),'focus loss')
  hit(esc)=.true.;call step_game(base+850*ms)
  call key_event(kr,.true.,.true.,base+900*ms)
  call step_game(base+1800*ms)
  call require(ticks==5.and.reset_percent==0,'repeat after focus return')
  call release(1850)
  call press
  call step_game(base+500*ms)
  call open_settings; call settings_action(1602)
  call step_game(base+1600*ms)
  call require(ticks==7.and.reset_percent==0,'settings round trip')
  call release(1700)
  call press
  call step_game(base+550*ms);call start(2)
  call step_game(base+800*ms)
  call require(room==2.and.ticks==1.and.reset_percent==0,'new bay')
  call release(850)
  phase=1
  call press
  call key_event(ke,.true.,.false.,base)
  call step_game(base+100*ms)
  call require(phase==2.and.ticks==2,'swap during pending hold')
  call key_event(ke,.false.,.false.,base+110*ms)
  hit(kh)=.true.;call step_game(base+130*ms)
  call require(replay>0.and.reset_percent==0,'solution cancels')
  hit(kh)=.true.;call step_game(base+800*ms)
  call step_game(base+1000*ms)
  call require(replay==0.and.ticks==3,'solution return')
  call release(1100)
  call focus_pause; cursor=2;hit(enter)=.true.;call step_game
  call require(view==running.and.ticks==0,'immediate menu restart')
  call action(1801);call action(run_test)
  call require(testing.and.custom.and.view==running,'test bay')
  do i=1,len(sheet%computer%keys)
     call advance(index(alphabet,sheet%computer%keys(i:i))-1,prior)
     if(station%id/=0)exit
  enddo
  banked=station%id;prior=elapsed
  call press;call step_game(base+250*ms);call release(300)
  call require(banked>0.and.station%id==banked.and.elapsed==prior+1,'checkpoint survives a tap')
  call press;call step_game(base+750*ms)
  call require(station%id==0.and.elapsed==0.and.available==0.and.testing,'intentional playtest restart')
  call release(800)
  call press;call step_game(base+350*ms)
  hit(62)=.true.;call step_game(base+450*ms)
  call require(view==workbench.and.reset_percent==0,'return to editor')
  call release(900)
  call action(1803);call action(run_test)
  call run_logic
  prior=ticks
  call press;call step_game(base+200*ms)
  call action(sim_hold);call step_game(base+910*ms)
  call require(halt.and.ticks>prior.and.reset_percent==0,'live panel pause')
  call release(950)
  call action(sim_hold)
  call press;call step_game(base+250*ms)
  call map_action(atlas);call step_game(base+300*ms);call close_map
  call step_game(base+900*ms)
  call require(live.and..not.halt.and.ticks>0.and.reset_percent==0,'map cancels')
  call release(950)
  call press
  config(4:5)=[3,2];call surface(.true.,ok)
  call step_game(base+400*ms);call paint
  call require(ok.and.pic((sw-512)/2+140,sh-15)==orange,'expanded desk strip')
  call step_game(base+750*ms)
  call require(halt.and.ticks==0.and.reset_percent==0,'live panel reset')
  call action(sim_hold);call step_game(base+2000*ms)
  call require(.not.halt.and.ticks>0,'live panel single trigger')
  call release(2050);call action(sim_edit)
  chosen=.false.;chosen(1)=.true.;original=board%wiring%c(1)%rot
  call press;call step_game(base)
  call require(board%wiring%c(1)%rot/=original.and.reset_percent==0,'editor rotate immediate')
  call release(80)
  print '(a,i0)','PASS reset hold checks ',checks
contains
  subroutine press
    base=base+4000*ms
    call key_event(kr,.true.,.false.,base)
  end subroutine
  subroutine release(after_ms)
    integer after_ms
    call key_event(kr,.false.,.false.,base+ms*after_ms)
  end subroutine
  subroutine require(valid,name)
    logical valid
    character(*) name
    if(.not.valid)then
       print *,name,view,ticks,elapsed,reset_percent
       error stop 'reset regression'
    endif
    checks=checks+1
  end subroutine
end program
