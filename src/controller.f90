! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
module controller
  use panel
  implicit none
  ! Physical SDL scancodes. Edge pulses survive until a simulation tick.
  logical :: held(0:511)=.false.,hit(0:511)=.false.
  integer,parameter :: ka=4,kd=7,ke=8,kh=11,km=16,kr=21,ks=22,kw=26,kx=27,kz=29, &
       enter=40,esc=41,space=44,fkey=9,right=79,left=80,down=81,up=82
  integer :: sound=0
contains
  subroutine focus_pause
    held=.false.; hit=.false.
    if(view/=running) return
    if(replay>0) call stop_demo
    call show_screen(paused)
  end subroutine
  subroutine change_screen(dest,from)
    integer dest,from
    return_to=from
    call show_screen(dest)
  end subroutine
  subroutine bay_index
    sel=unlocked
    call loadrm(sel)
    call show_screen(index_view)
  end subroutine
  subroutine step_game
    integer dy,dx,dir,jump,swap,n,old
    logical accept
    clock60=clock60+1; scene_time=scene_time+1
    notice=max(0,notice-1); sound=0
    dy=merge(1,0,hit(down).or.hit(ks))-merge(1,0,hit(up).or.hit(kw))
    dx=merge(1,0,hit(right).or.hit(kd))-merge(1,0,hit(left).or.hit(ka))
    accept=hit(enter).or.hit(space).or.hit(88)
    if(hit(km)) then
       mute=1-mute; notice=64
       call persist(.true.)
       sound=9
    endif
    if(view/=running.and.accept) sound=10
    if(view==title.or.view==paused) then
       n=merge(4,5,view==title)
       cursor=modulo(cursor-1+dy,n)+1
       if(dy/=0) sound=9
    endif
    select case(view)
    case(title)
       if(hit(esc)) cursor=4
       if(accept) then
          select case(cursor)
          case(1)
             call start(merge(1,unlocked,finished))
          case(2)
             call bay_index
          case(3)
             call change_screen(guide,title)
          case(4)
             quit=.true.
          end select
       endif
    case(index_view)
       old=sel
       sel=min(unlocked,max(1,sel+dx+dy*4))
       if(old/=sel) then
          call loadrm(sel)
          sound=9
       endif
       if(accept) call start(sel)
       if(hit(esc)) call show_screen(title)
    case(guide)
       if(accept.or.hit(esc)) call show_screen(return_to)
    case(paused)
       if(hit(esc)) then
          call show_screen(running)
       else if(accept) then
          select case(cursor)
          case(1)
             call show_screen(running)
          case(2)
             n=room; call start(n)
          case(3)
             call change_screen(guide,paused)
          case(4)
             call play_demo
          case(5)
             call show_screen(title)
          end select
       endif
    case(running)
       if(replay/=0) then
          if(hit(kh).or.hit(esc)) then
             call stop_demo
          else
             call demo_tick
             sound=noise
             noise=0
          endif
       else if(hit(esc)) then
          call show_screen(paused)
       else if(hit(kr)) then
          n=room; call start(n)
          sound=10
       else if(hit(kh).and.dead==0) then
          call play_demo
       else if(held(kz).or.hit(kz)) then
          if(rewinding==0.and.available>0) sound=11
          call back(3)
          elapsed=elapsed+1
       else if(dead/=0) then
          error_time=error_time+1
          elapsed=elapsed+1
          if(error_time>=27) then
             ! Start before takeoff, not in free fall over a live wire.
             call back(36)
             do while(ground==0.and.available>0)
                call back(1)
             enddo
             call back(9)
             sound=11
          endif
       else
          rewinding=max(0,rewinding-1)
          elapsed=elapsed+1
          dir=merge(1,0,held(right).or.held(kd).or.hit(right).or.hit(kd)) - &
              merge(1,0,held(left).or.held(ka).or.hit(left).or.hit(ka))
          jump=merge(1,0,held(space).or.held(up).or.held(kw).or.hit(space).or.hit(kw).or.hit(up))
          swap=merge(1,0,hit(ke).or.hit(kx))
          call record_frame
          call cycle(dir,jump,swap)
          if(noise/=0) sound=noise
          if(dead/=0) death_count=death_count+1
          if(won/=0) call finish_room
       endif
    case(cleared)
       if(accept.and.scene_time>15) then
          if(room==nroom) then
             call show_screen(ending)
             sound=12
          else
             n=room+1; call start(n)
          endif
       else if(hit(kr)) then
          n=room; call start(n)
       else if(hit(esc)) then
          call show_screen(title)
       endif
    case(ending)
       if(accept) call bay_index
       if(hit(esc)) call show_screen(title)
    end select
    hit=.false.
  end subroutine
end module
