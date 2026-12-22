! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
module recordings
  use layouts
  implicit none
  character(*),parameter :: alphabet='0123456789ABCDEF'
  character(max_ticks) :: captured
  character(:),allocatable :: film
  integer :: return_regs(nreg),return_tape(nreg,900),return_state(6),end_hold
contains
  subroutine begin_tape
    call reset
    error_time=0; head=0; available=0; rewinding=0; replay=0
    elapsed=0; death_count=0
  end subroutine
  subroutine advance(mask,event_sound)
    ! Used for live input, watching and checking a recording. Score time
    ! includes death recovery and rewind, even when the register clock falls.
    integer mask,event_sound
    event_sound=0
    elapsed=elapsed+1
    if(mask==15) then
       if(rewinding==0.and.available>0) event_sound=11
       call back(3)
    else if(dead/=0) then
       error_time=error_time+1
       if(error_time>=27) then
          call back(36)
          do while(ground==0.and.available>0)
             call back(1)
          enddo
          call back(9)
          event_sound=11
       endif
    else
       rewinding=max(0,rewinding-1)
       call record_frame
       call cycle(mod(mask,4)-1,ibits(mask,2,1),ibits(mask,3,1))
       event_sound=noise
       if(dead/=0) death_count=death_count+1
    endif
  end subroutine
  logical function check_route(b,r)
    type(layout) b
    type(route) r
    integer i,m,s
    check_route=.false.; r%prize=0
    if(.not.allocated(r%keys)) return
    if(len(r%keys)<1.or.len(r%keys)>max_ticks) return
    if(fault(b)/='') return
    call install_layout(b)
    call begin_tape
    do i=1,len(r%keys)
       m=index(alphabet,r%keys(i:i))-1
       if(m<0.or.(mod(m,4)==3.and.m/=15).or.won/=0) return
       call advance(m,s)
    enddo
    check_route=won==1.and.dead==0
    if(check_route) r%prize=tube
  end function
  function status_of(p) result(state)
    type(page) p
    character(21) state
    state='DRAFT'
    if(fault(p%plan)/='') return
    state='VALID / UNVERIFIED'
    if(.not.allocated(p%solution%keys)) return
    state='VERIFIED'
    if(p%solution%prize==1) state='VERIFIED + TUBE'
  end function
  subroutine watch_route(r)
    type(route) r
    if(.not.allocated(r%keys)) return
    return_regs=regs; return_tape=tape
    return_state=[head,available,elapsed,rewinding,error_time,death_count]
    film=r%keys; speed=1; freeze=.false.; watching=.true.
    call rewind_film
    call show_screen(running)
  end subroutine
  subroutine rewind_film
    call begin_tape
    end_hold=0; watch_at=0; freeze=.false.
  end subroutine
  subroutine leave_film
    watching=.false.; regs=return_regs; tape=return_tape
    head=return_state(1); available=return_state(2); elapsed=return_state(3)
    rewinding=return_state(4); error_time=return_state(5); death_count=return_state(6)
  end subroutine
  subroutine project_frame(s)
    integer i,s
    if(freeze) return
    if(watch_at>=len(film)) then
       end_hold=end_hold+1
       if(end_hold>72) call leave_film
       return
    endif
    do i=1,speed
       watch_at=watch_at+1
       call advance(index(alphabet,film(watch_at:watch_at))-1,s)
       if(watch_at==len(film)) exit
    enddo
  end subroutine
end module
