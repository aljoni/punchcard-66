! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
module recordings
  use layouts
  implicit none
  character(*),parameter :: alphabet='0123456789ABCDEF'
  integer,parameter :: invalid_bay=1,unknown_bay=2,machine_bay=3,creator_bay=4,replayed_bay=5
  character(17),parameter :: badges(0:5)=[character(17)::'ALL STATES','INVALID','UNVERIFIED',&
       'MACHINE VERIFIED','CREATOR VERIFIED','REPLAY VERIFIED']
  type recovery_point
     integer :: id=0,state(nreg)=0,drops(0:2)=0
     integer(8),allocatable :: circuit(:)
     type(inventory) :: pockets
  end type
  type(recovery_point) :: station,return_station
  type(inventory),save :: suspended
  type(paper_tape),save :: suspended_log
  type(handling),allocatable :: film_ops(:)
  type(handling),save :: hand_log(max_ticks)
  integer :: hand_count=0,film_count=0
  character(max_ticks) :: captured
  logical :: legacy_film=.false.
  character(:),allocatable :: film
  integer(8),allocatable,save :: saved_bits(:),saved_history(:,:)
  integer :: old_fall(0:2),old_falls(0:2,900)
  integer :: return_regs(nreg),return_tape(nreg,900),return_state(6),end_hold
contains
  include 'handling.inc'
  subroutine begin_tape
    station=recovery_point()
    call reset
    call allocate_tape
    error_time=0; head=0; available=0; rewinding=0; replay=0
    elapsed=0; death_count=0
  end subroutine
  subroutine advance(mask,event_sound)
    ! Used for live input, watching and checking a recording. Score time
    ! includes death recovery and rewind, even when the register clock falls.
    integer mask,event_sound,key
    event_sound=0
    elapsed=elapsed+1
    if(mask==15) then
       if(rewinding==0.and.available>0) event_sound=11
       call back(3)
    else if(dead/=0) then
       error_time=error_time+1
       if(error_time>=27) then
          if(station%id>0)then
             call cut_video
             regs=station%state;falling=station%drops
             if(allocated(station%pockets%bin))then
                freight=station%pockets;call forget_paper
             endif
             if(rack%n>0)call restore_board(station%circuit)
             head=0;available=0;error_time=0;rewinding=9;event_sound=11
             return
          endif
          call back(36)
          do while(ground==0.and.available>0)
             call back(1)
          enddo
          call back(9)
          if(wide_world.and.available==0.and.(ground==0.or.ticks>0))then
             ! A long fall or a dropped core can exhaust a short tape.
             call reset
             head=0;error_time=0;rewinding=9
          endif
          event_sound=11
       endif
    else
       rewinding=max(0,rewinding-1)
       call record_frame
       call cycle(mod(mask,4)-1,ibits(mask,2,1),ibits(mask,3,1))
       if(wide_world.and.ground==1.and.dead==0.and.won==0.and.has_unit)then
          key=query(flags,cell_of(px),cell_of(py-1))
          if(key/=0.and.key/=station%id)then
             ! Activating a flag establishes a new rewind origin. No copy
             ! of the static map or a second ring of world frames is needed.
             station%id=key;station%state=regs;station%drops=falling
             if(rack%n>0)station%circuit=bits
             if(allocated(freight%bin))then
                station%pockets=freight;call forget_paper
             endif
             head=0;available=0;noise=5
          endif
       endif
       event_sound=noise
       if(dead/=0) death_count=death_count+1
    endif
  end subroutine
  logical function check_route(b,r)
    type(layout) b
    type(input_run) r
    integer i,m,s
    check_route=.false.; r%prize=0
    if(.not.allocated(r%keys)) return
    if(len(r%keys)<1.or.len(r%keys)>max_ticks) return
    if(b%wiring%bench.or.fault(b)/='') return
    call install_layout(b)
    if(memory_error)return
    call begin_tape
    if(memory_error)return
    m=0
    do i=1,len(r%keys)
       if(won/=0)return
       if(.not.route_step(r%keys(i:i),s,r%events,m,r%legacy_lift))return
    enddo
    if(allocated(r%events))then
       if(m/=size(r%events))return
    endif
    check_route=won==1.and.dead==0
    if(check_route) r%prize=tube
  end function
  integer function verification(p,issue) result(code)
    character(*),optional :: issue
    type(page) p
    code=invalid_bay
    if(present(issue))then
       if(issue/='')return
    else
       if(fault(p%plan)/='')return
    endif
    code=unknown_bay
    if(allocated(p%computer%keys)) code=merge(replayed_bay,machine_bay,p%computer%rechecked)
    if(allocated(p%solution%keys)) then
       if(.not.p%solution%rechecked) then
          code=creator_bay
       else if(code/=machine_bay) then
          code=replayed_bay
       endif
    endif
  end function
  function status_of(p,issue) result(state)
    character(*),optional :: issue
    type(page) p
    character(25) state
    state=badges(verification(p,issue))
    if(p%plan%wiring%bench) state='WORKBENCH'
    if(max(p%solution%prize,p%computer%prize)==1) state=trim(state)//' + TUBE'
  end function
  integer function deck_status(v) result(code)
    type(volume) v
    integer i,k
    code=invalid_bay
    if(v%n==0) return
    code=verification(v%bays(1))
    do i=2,v%n
       k=verification(v%bays(i))
       if(k==replayed_bay.and.code>=3) code=k
       if(code==replayed_bay.and.k>=3) cycle
       code=min(code,k)
    enddo
  end function
  subroutine watch_route(r,computer,failed)
    logical,optional :: computer,failed
    type(input_run) r
    if(.not.allocated(r%keys)) return
    return_station=station;old_fall=falling;old_falls=fall_tape
    return_regs=regs; return_tape=tape
    if(rack%n>0) then
       saved_bits=bits; saved_history=history_bits
    endif
    return_state=[head,available,elapsed,rewinding,error_time,death_count]
    computer_film=.false.; failed_film=.false.; step_film=.false.
    if(present(computer)) computer_film=computer
    if(present(failed)) failed_film=failed
    if(allocated(film_ops))deallocate(film_ops)
    if(allocated(r%events))film_ops=r%events
    if(allocated(freight%bin))then
       suspended=freight
       suspended_log=journal
    endif
    legacy_film=r%legacy_lift
    film=r%keys; speed=1; freeze=.false.; watching=.true.
    call rewind_film
    call show_screen(running)
  end subroutine
  subroutine rewind_film
    call begin_tape
    film_count=0;end_hold=0; watch_at=0; freeze=.false.
  end subroutine
  subroutine leave_film
    if(allocated(suspended%bin))then
       freight=suspended;journal=suspended_log
       suspended=inventory();suspended_log=paper_tape()
    endif
    station=return_station;falling=old_fall;fall_tape=old_falls
    watching=.false.; computer_film=.false.; failed_film=.false.; regs=return_regs; tape=return_tape
    if(rack%n>0) then
       history_bits=saved_history
       call restore_board(saved_bits)
    endif
    head=return_state(1); available=return_state(2); elapsed=return_state(3)
    rewinding=return_state(4); error_time=return_state(5); death_count=return_state(6)
  end subroutine
  subroutine project_frame(s)
    integer i,s
    if(freeze.and..not.step_film) return
    if(speed==0.and.mod(clock60,2)==1.and..not.step_film) return
    if(watch_at>=len(film)) then
       if(failed_film) then
          freeze=.true.; step_film=.false.; return
       endif
       end_hold=end_hold+1
       if(end_hold>72) call leave_film
       return
    endif
    do i=1,merge(1,max(1,speed),step_film)
       watch_at=watch_at+1
       walkmask=index(alphabet,film(watch_at:watch_at))-1
       if(.not.route_step(film(watch_at:watch_at),s,film_ops,film_count,legacy_film))then
          freeze=.true.;failed_film=.true.;exit
       endif
       if(watch_at==len(film)) exit
    enddo
    step_film=.false.
  end subroutine
end module
