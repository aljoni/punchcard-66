! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! Also compiles with the released v1.4 sources. --trace writes all older
! campaign and facility ticks. --film records an unassisted vertical jump.
program landing_trials
  use controller
  use display
  implicit none
  type(volume),save :: testbay,other
  integer :: i,j,k,x,y,u,v,t,now,s,tests=0,crossings=0,total=0,run_no=0
  integer :: saved_tick(nreg),before_y,after_y
  character(80) :: trace_arg,err
  logical :: ok
  character(:),allocatable :: data
  writing=.false.;root=''
  call get_command_argument(1,trace_arg)
  if(trace_arg=='--trace')then
     open(67,file='build/older.bin',access='stream',form='unformatted',status='replace')
     do i=1,12
        call loadrm(i)
        do j=offset(i),offset(i+1)-1
           do k=1,records(j)/16
              call log_tick(mod(records(j),16))
           enddo
        enddo
        call require(won==1.and.tube==1,'original route')
     enddo
     call older('tests/v120/logic-works.p66deck.txt')
     call older('tests/v130/facilities.p66deck.txt')
     close(67)
     print *,total,' reference ticks',crossings,' upwards crossings on live rails'
     stop
  endif
  call sample
  if(trace_arg=='--film')then
     call surface(.false.,ok)
     call require(ok,'video')
     open(68,file='build/contact.bgr0',access='stream',form='unformatted',status='replace')
     do i=1,68
        call shuttle(1,ticks,x,before_y)
        y=py
        call advance(5,s)
        call shuttle(1,ticks,x,after_y)
        call level
        call frame(px/16-6,y/16-16,12,16,frost)
        call box(x/16,before_y/16,lw(1)/16,1,frost)
        call frame(px/16-6,py/16-16,12,16,lemon)
        call box(x/16,after_y/16,lw(1)/16,1,mint)
        call box(0,0,512,67,ink)
        call stamp(14,10,'TICK '//num(ticks)//'   FEET '//num(py)//'   LIFT '//num(after_y)//'   UNITS 1/16 PX',1,milk)
        call stamp(14,27,'PREVIOUS',1,frost)
        call stamp(79,27,'BODY',1,lemon)
        call stamp(120,27,'SURFACE',1,mint)
        call stamp(14,44,merge('ON SHUTTLE','OFF LIFT  ',ground==2),2,merge(mint,peach,ground==2))
        write(68)classic
        if(i>=27.and.i<=31)print *,i,y,before_y,py,after_y,ground
     enddo
     close(68)
     stop
  endif
  if(trace_arg=='--bay')then
     call record_trial
     stop
  endif
  call trials
  print '(a,i0)','PASS landing checks ',tests
contains
  subroutine sample
    integer n
    associate(b=>testbay%bays(1)%plan)
      b%info%name='TRANSFER TEST'
      b%info%note='HOLD JUMP FROM SPAWN FOR THE LIFT. WALK LEFT FOR THE KEY. JUMP UP THROUGH A. E SWAPS THE RAILS.'
      do n=0,31
         call add_part(b,component(0,1,n,14))
      enddo
      do n=6,14
         call add_part(b,component(0,merge(2,3,n<11),n,12))
      enddo
      call add_part(b,component(0,1,5,12))
      call add_part(b,component(0,robot,17,13))
      call add_part(b,component(0,punch,9,13))
      call add_part(b,component(0,bonus,25,10))
      call add_part(b,component(0,outlet,30,13))
      call add_part(b,component(0,car,16,11,4,4,1,16))
      call add_part(b,component(0,car,23,12,4,2,6,63))
      call require(fault(b)=='',fault(b))
      call install_layout(b);call begin_tape
    end associate
  end subroutine
  subroutine older(path)
    character(*) path
    integer a,b
    data=load_text(path,max_file)
    call unpack(data,other,.false.,err)
    call require(err=='',err)
    do a=1,other%n
       associate(p=>other%bays(a))
         call install_layout(p%plan);call begin_tape
         do b=1,len(p%computer%keys)
            call log_tick(index(alphabet,p%computer%keys(b:b))-1)
         enddo
         call require(won==1.and.tube==1,'facility or logic')
       end associate
    enddo
  end subroutine
  subroutine log_tick(mask)
    integer mask,old,xx,yy
    old=py
    call advance(mask,s)
    total=total+1
    write(67)regs,falling,rack%n
    if(rack%n>0)write(67)bits
    if(py>=old.or.phase==0)return
    yy=cell_of(old)
    if(py>=yy*tile)return
    do xx=cell_of(px-hw),cell_of(px+hw-1)
       if(material(xx,yy)==phase+1)then
          crossings=crossings+1
          if(room>0)print *,room,ticks,' live rail from below'
          return
       endif
    enddo
  end subroutine
  subroutine require(condition,what)
    logical condition
    character(*) what
    if(.not.condition)then
       print *,'FAIL ',what, ticks,px,py,vy,ground
       error stop
    endif
    tests=tests+1
  end subroutine
  subroutine record_trial
    integer n,m
    logical leftward
    character(600) buttons
    leftward=.true.
    do n=1,len(buttons)
       if(px<=9*tile+128)leftward=.false.
       m=merge(0,2,leftward)
       if(n<=48)m=5
       if(.not.leftward.and.px>=22*tile.and.px<26*tile)m=m+4
       buttons(n:n)=alphabet(m+1:m+1)
       call advance(m,s)
       if(won==1)exit
    enddo
    call require(won==1.and.tube==1,'control recording')
    testbay%bays(1)%computer%keys=buttons(:n)
    data=packed(testbay,'BAY')
    call unpack(data,other,.false.,err)
    call require(err=='',err)
    open(69,file='build/transfer-test.p66bay',status='replace',access='stream',form='unformatted')
    write(69)data
    close(69)
    print *,n,' recorded'
  end subroutine
  subroutine drop_at(when,pos,height,down,across_speed)
    integer when,pos,height,down,across_speed
    call reset
    ground=0;ticks=when;px=pos;py=height;vy=down;vx=across_speed
    call cycle(sign(1,across_speed)*min(1,abs(across_speed)),1,0)
  end subroutine
  subroutine trials
    integer tickstate(nreg),edge,hitcount,slot,sign_x,x0,y0
    type(layout) machine
    logical solid
    ! Ordinary button stream, no position changes.
    do t=1,29
       call advance(5,s)
    enddo
    call require(py==2848.and.ground==2.and.vy==0,'rising surface crosses airborne feet')
    tickstate=regs
    call back(1)
    call require(py==2856.and.vy==32.and.ground==0,'rewind to last airborne frame')
    call advance(5,s)
    call require(all(tickstate==regs),'exact landing after rewind')
    do t=1,190
       call advance(5,s)
       call shuttle(1,ticks,u,v)
       call require(ground==2.and.py==v.and.vy==0,'dwells and reversals')
    enddo
    call advance(1,s);call advance(5,s)
    call require(ground==0.and.vy<0,'jump from lift')
    ! Fractional and exact edges, resolved X first, as for stationary floors.
    do sign_x=-1,1,2
       edge=merge(lx(1)-hw,lx(1)+lw(1)+hw,sign_x==1)
       do i=-1,1
          call drop_at(28,edge+sign_x*i,2856,100,0)
          call require((ground==2).eqv.(i==1),'half-open edge')
          call drop_at(28,edge+sign_x*(i-32),2856,32,32*sign_x)
          call require((ground==2).eqv.(i==1),'moving onto edge')
          call drop_at(28,edge+sign_x*(i+32),2856,32,-32*sign_x)
          call require((ground==2).eqv.(i==1),'leaving edge')
       enddo
    enddo
    call drop_at(28,sx,2865,70,0)
    call require(ground==0,'already below old top')
    call drop_at(28,sx,2856,-50,0)
    call require(ground==0,'jump up through shuttle')
    call drop_at(28,sx,2864,0,0)
    call require(ground==2,'at old top stationary')
    call drop_at(31,sx,2815,12,0)
    call require(ground==0,'descending outpaces feet')
    call drop_at(31,sx,2815,40,0)
    call require(ground==2.and.py==2832,'catch descending shuttle')
    call drop_at(32,sx,2837,12,0)
    call require(ground==2.and.py==2848,'machinery first descending contact')
    ! Fastest valid vertical transport. Check every phase and sixteenth
    ! around the lower edge of the contact interval.
    ly(1)=7*tile;ly2(1)=11*tile;lp(1)=16
    do t=1,62
       call shuttle(1,t-1,x0,y0);call shuttle(1,t,x,y)
       do i=-101,65
          call drop_at(t-1,sx,y+i,100,0)
          call require((ground==2).eqv.(i>=-100.and.i<=max(0,y0-y)),'maximum relative speed')
          if(ground==2)call require(py==y.and.vy==0,'exact support')
       enddo
    enddo
    call install_layout(testbay%bays(1)%plan);call begin_tape
    deck(17,9)=1
    call drop_at(30,sx,2820,20,0)
    call require(.not.solid(px,py,hw,hh,0),'headroom')
    deck(17,9)=0
    ! Force the moving top to cross into a low ceiling.
    ly(1)=11*tile-8;ly2(1)=12*tile-8;deck(17,9)=1
    call drop_at(30,sx,2819,20,0)
    call require(ground==0.and..not.solid(px,py,hw,hh,0),'no lift through steel')
    call install_layout(testbay%bays(1)%plan);call begin_tape
    px=8*tile+128;phase=1;hitcount=0
    do t=1,46
       call advance(5,s)
       if(py<12*tile.and.vy<0)hitcount=hitcount+1
    enddo
    call require(hitcount>0.and.ground==1.and.py==12*tile,'jump up and land on active rail')
    saved_tick=regs
    call advance(9,s)
    call require(phase==2.and.ground==0,'swap while supported')
    call back(1)
    call require(all(saved_tick==regs),'rewind across swap')
    py=12*tile+1;ground=0;vy=19;phase=2
    call advance(9,s)
    call require(phase==1.and.ground==0.and.py==12*tile+20,'activation inside body')
    py=12*tile-1;vy=19;phase=2
    call advance(9,s)
    call require(ground==1.and.py==12*tile,'activation before descent')
    py=12*tile+1;vy=-24;ground=0;phase=2;jhold=1
    call advance(13,s)
    call require(py==12*tile-23.and.ground==0.and.phase==1,'switch during ascent')
    px=6*tile+hw;py=12*tile+100;vx=-32
    call advance(4,s)
    call require(px==6*tile+hw.and.vx==0,'adjacent steel remains solid')
    px=12*tile;py=12*tile-2;vy=6
    call advance(9,s)
    call require(phase==2.and.ground==1.and.py==12*tile,'B live')
    ! Power the moving shuttle from a circuit. Checkpoint rewind origin
    ! saves its phase. Repeating from the flag must produce the same ride.
    machine=testbay%bays(1)%plan
    machine%wiring%wide=.true.
    call add_part(machine,component(0,flag_part,18,13))
    call put_chip(machine%wiring,g_lift,16,11)
    call put_chip(machine%wiring,g_high,3,5);call connect(machine%wiring,2,1)
    call require(fault(machine)=='',fault(machine))
    call install_layout(machine);call begin_tape
    px=18*tile+128;call advance(1,s)
    call require(station%id>0,'checkpoint set')
    do j=1,2
       do t=1,32
          call advance(5,s)
       enddo
       call require(ground==2,'powered lift')
       if(j==1)then
          saved_tick=regs;slot=int(bits(1))
          dead=1
          do i=1,27
             call advance(1,s)
          enddo
          call require(ticks==1.and.available==0,'recovery')
       else
          call require(all(saved_tick==regs).and.slot==bits(1),'checkpoint including motor')
       endif
    enddo
    call record_trial_from_start
  end subroutine
  subroutine record_trial_from_start
    call install_layout(testbay%bays(1)%plan);call begin_tape
    call record_trial
    call require(index(data,'P66 BAY 4 4')==1,'version new contact rule')
    call watch_route(other%bays(1)%computer)
    do t=1,29
       call project_frame(s)
    enddo
    call require(ground==2,'watch new landing')
    call leave_film
    data=load_text('tests/v140/transfer-test.p66bay.txt',max_file)
    call unpack(data,other,.false.,err)
    call require(err==''.and.packed(other,'BAY')==data,'archived v1.4 clip round trip')
    testbay%bays(2)=other%bays(1);testbay%n=2;testbay%collection=.true.
    data=packed(testbay,'DECK')
    call unpack(data,other,.false.,err)
    call require(err==''.and.packed(other,'DECK')==data,'mixed physics recordings')
    call watch_route(other%bays(2)%computer)
    do t=1,29
       call project_frame(s)
    enddo
    call require(ground==0.and.py==2888,'preserve actual old miss in movie')
    call leave_film
    call begin_tape
    do t=1,29
       call advance(5,s)
    enddo
    call require(ground==2.and.py==2848,'old movie cannot affect live play')
  end subroutine
end program
