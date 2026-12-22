! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
module projects
  use recordings
  implicit none
  character(24),parameter :: sample_names(11)=[character(24)::'EMPTY WORKBENCH','SWITCH AND LAMP','TRUTH TABLE',&
    'INVERTER LOOP','CROSS COUPLED MEMORY','HALF ADDER','FULL ADDER','BINARY COUNT','TRAFFIC CONTROL','HEX READOUT','MUSIC BOX']
  character(18),parameter :: works_name(8)=[character(18)::'PATCH TUESDAY','NEGATIVE SPACE','TWO MAN RULE','EITHER BANK',&
    'SPLIT DECISION','HOLD THE LINE','CLOCK SKEW','NIGHT DISPATCH']
  character(56),parameter :: direction_card(8)=[character(56)::&
    'E AT THE SWITCH EXTENDS THE BRIDGE. JUMP FOR THE TUBE.',&
    'CUT POWER AT THE SWITCH. NOTICE THE INVERTER.',&
    'PARK THE CORE ON ITS PLATE AND FLIP THE UPPER SWITCH.',&
    'EITHER SWITCH OPENS THE GATE. TRY THE HIGH ROAD.',&
    'ONLY ONE SWITCH MUST BE ON. CHECK THE TWO LAMPS.',&
    'LAND ON THE PLATE TO SET MEMORY. AVOID THE RESET.',&
    'WAIT FOR GREEN. CROSS BEFORE THE NEXT PULSE.',&
    'ARM BOTH BANKS. TAP THE PLATE THEN TIME THE BEAM.']
  character(24),parameter :: press_names(10)=[character(24)::'TWELVE LIGHTS','NIGHT TRAFFIC','ODOMETER',&
    'DUPLICATOR','SORTING OFFICE','NEGATIVE COPY','CHASE LIGHTS','FLIGHT RECORDER','TAPE ORGAN','DUPLEX MIXER']
  character(56),parameter :: press_tips(10)=[character(56)::&
    'A CARD RUNS THROUGH TWELVE LAMPS AND FEEDS ITSELF.',&
    'THREE TRACKS CYCLE THE SIGNALS. CHANGE THE TIMING.',&
    'TWELVE ROWS DRIVE THREE HEX DIGITS.',&
    'MATCHED TRANSPORTS COPY EVERY ROW IN PARALLEL.',&
    'ROW 12 CHOOSES WHICH BIN RECEIVES EACH CARD.',&
    'TWELVE INVERTERS MAKE A NEGATIVE OF THE ORIGINAL.',&
    'AN EIGHT TRACK LOOP CHASES THE LIGHTS.',&
    'EIGHT CLOCKS LEAVE A PAPER RECORD FOR PLAYBACK.',&
    'THE TAPE LOOP PLAYS A SCALE. TRY A CHORD.',&
    'XOR MIXES CARD AND TAPE TO PRINT A NEW REEL.']
  character(24),parameter :: print_names(8)=[character(24)::'FIRST IMPRESSION','KEY PUNCH','COLUMN BY COLUMN',&
    'IN GOOD ORDER','SORTING OFFICE','SECOND GENERATION','CONTINUOUS FEED','THE PROGRAMME ROOM']
  character(56),parameter :: print_tips(8)=[character(56)::&
    'B TAKE THE CARD. CARRY IT RIGHT. B LOAD THE READER.',&
    'B PUNCH ROWS 12 AND 0 IN COLUMN 1. LOAD THE READER.',&
    'E AT THE BUTTON STEPS ONE COLUMN. LIGHT LAMP ONE.',&
    'FEED ROW 12 BEFORE ROW 11. B TO REORDER THE STACK.',&
    'SEND ONE TO EACH BIN. E TO DIVERT, EJECT AND LOAD.',&
    'E FIRES THE PUNCH. CARRY THE COPY TO THE READER.',&
    'B SPLICE A LOOP. HOLD POWER THROUGH THE JOIN.',&
    'PAIR A PUNCHED COPY WITH THE LIFT DRIVE TAPE.']
  integer,parameter :: gap_at(8)=[12,13,12,15,14,23,13,30]
contains
  include 'printshop.inc'
  include 'facilities.inc'
  subroutine put_chip(r,k,x,y,arg,duty,initial,rot)
    type(patch) r
    integer k,x,y
    integer,optional :: arg,duty,initial,rot
    if(r%serial>=99999999) return
    if(.not.reserve(r,r%n+1,r%m)) return
    r%n=r%n+1
    associate(p=>r%c(r%n))
      p=standard_chip(k,x,y); p%id=r%serial; r%serial=r%serial+1
      if(present(arg)) p%arg=arg
      if(present(duty)) p%duty=duty
      if(present(initial)) p%initial=initial
      if(present(rot)) p%rot=rot
    end associate
  end subroutine
  subroutine connect(r,a,b,ip,ch,op,bend)
    type(patch) r
    integer a,b
    integer,optional :: ip,ch,op,bend
    if(.not.reserve(r,r%n,r%m+1)) return
    r%m=r%m+1
    associate(w=>r%l(r%m))
      w=lead(r%c(a)%id,1,r%c(b)%id,1,1,0)
      if(present(ip)) w%ip=ip
      if(present(ch)) w%ch=ch
      if(present(op)) w%op=op
      if(present(bend)) w%bend=bend
    end associate
  end subroutine
  subroutine project_card(b,id)
    type(layout),intent(out) :: b
    integer id,i,k,x,y
    integer,parameter :: phases(3)=[0,135,105]
    b%info%name=sample_names(id); b%info%author='UNIT 06'; b%info%tags='WORKBENCH'
    b%info%note='RUN THEN CLICK SWITCHES. PAUSE AND STEP TO SEE EACH CHANGE.'
    associate(r=>b%wiring)
      r%bench=.true.
      select case(id)
      case(2)
         call put_chip(r,g_key,7,8); call put_chip(r,g_lamp,23,8); call connect(r,1,2)
      case(3)
         call put_chip(r,g_key,2,5); call put_chip(r,g_key,2,11)
         do i=1,8
            x=8+(i-1)/4*13; y=4+mod(i-1,4)*3
            call put_chip(r,i,x,y); k=r%n
            call put_chip(r,g_lamp,x+6,y)
            call connect(r,1,k)
            if(inputs(r%c(k))==2) call connect(r,2,k,2,2)
            call connect(r,k,k+1,1,3)
         enddo
      case(4)
         call put_chip(r,g_not,12,8); call connect(r,1,1)
         call put_chip(r,g_lamp,21,8); call connect(r,1,2,1,2)
         b%info%note='PAUSE AND STEP. THE INVERTER FEEDS ITSELF. PROBE ITS OUTPUT.'
      case(5)
         call put_chip(r,g_button,4,5); call put_chip(r,g_button,4,11)
         call put_chip(r,g_nor,14,5); call put_chip(r,g_nor,16,11,initial=1)
         call connect(r,1,3); call connect(r,2,4,2,2)
         call connect(r,4,3,2,3); call connect(r,3,4,1,4)
         do i=1,2
            call put_chip(r,g_lamp,25,6*i-1); call connect(r,i+2,i+4,1,i+2)
         enddo
      case(6,7)
         call put_chip(r,g_key,3,4); call put_chip(r,g_key,3,9)
         call put_chip(r,g_xor,10,5); call put_chip(r,g_and,10,10)
         do i=3,4
            call connect(r,1,i); call connect(r,2,i,2,2)
         enddo
         if(id==7) then
            call put_chip(r,g_key,3,13); call put_chip(r,g_xor,17,5)
            call put_chip(r,g_and,17,9); call put_chip(r,g_or,22,11)
            do i=6,7
               call connect(r,3,i,1,4); call connect(r,5,i,2,3,bend=1)
            enddo
            call connect(r,4,8,2,2); call connect(r,7,8)
         endif
         call put_chip(r,g_lamp,27,5); call connect(r,merge(6,3,id==7),r%n,1,4)
         call put_chip(r,g_lamp,27,11); call connect(r,merge(8,4,id==7),r%n,1,3)
         b%info%note='SWITCHES ON LEFT. SUM ABOVE CARRY ON THE RIGHT.'
      case(8,10)
         call put_chip(r,g_clock,4,6,30,15)
         call put_chip(r,g_button,4,11)
         call put_chip(r,g_count,12,8); call connect(r,1,3); call connect(r,2,3,2,2)
         call put_chip(r,merge(g_panel,g_digit,id==8),26,8)
         do i=1,4
            call put_chip(r,g_lamp,18,1+3*i)
            call connect(r,3,r%n,1,i,i); call connect(r,3,4,i,i,i,bend=1)
         enddo
         b%info%note='BIT ZERO AT THE TOP. HOLD THE BUTTON TO RESET.'
      case(9)
         do i=1,3
            y=2+3*i
            call put_chip(r,g_clock,8,y,240,merge(30,105,i==2),phases(i))
            call put_chip(r,g_rgb,22,y)
            call connect(r,r%n-1,r%n,merge(1,2,i==1),i)
            if(i==2) call connect(r,r%n-1,r%n,1,4)
         enddo
      case(11)
         do i=1,4
            y=1+i*3
            call put_chip(r,g_clock,5,y,96,18,24*(i-1))
            call put_chip(r,g_lamp,15,y)
            call put_chip(r,g_tone,25,y,220+55*i)
            call connect(r,r%n-2,r%n-1,1,i); call connect(r,r%n-2,r%n,1,i)
         enddo
      end select
    end associate
  end subroutine
  subroutine works_card(b,id)
    type(layout),intent(out) :: b
    integer id,i,j,k
    b%info%name=works_name(id); b%info%author='UNIT 06'; b%info%note=direction_card(id)
    b%info%tags='LOGIC WORKS'; b%style=1+mod(id-1,4)
    do i=0,31
       if((id==1.or.id==5).and.i>=12.and.i<=20) cycle
       call add_part(b,component(0,1,i,15))
    enddo
    call add_part(b,component(0,robot,2,14))
    call add_part(b,component(0,punch,4,14))
    if(id==8) then
       call add_part(b,component(0,outlet,2,9))
       do i=0,21
          call add_part(b,component(0,1,i,10))
       enddo
    else if(id==4.or.id==6) then
       call add_part(b,component(0,outlet,29,12))
       do i=27,31
          call add_part(b,component(0,1,i,13))
       enddo
    else
       call add_part(b,component(0,outlet,29,14))
    endif
    if(id==4) then
       call add_part(b,component(0,bonus,15,9))
    else
       call add_part(b,component(0,bonus,24,11))
    endif
    do i=0,2
       call add_part(b,component(0,2,24+i,13))
    enddo
    associate(r=>b%wiring)
      select case(id)
      case(1,5)
         call put_chip(r,g_key,7,14,initial=merge(1,0,id==5))
         if(id==5) then
            call put_chip(r,g_key,10,14,initial=1)
            call put_chip(r,g_xor,15,6); call connect(r,1,3); call connect(r,2,3,2,2)
            do i=1,2
               call put_chip(r,g_lamp,4+i*3,9); call connect(r,i,r%n,1,i)
            enddo
         endif
         k=merge(3,1,id==5)
         call put_chip(r,g_joint,16,10); j=r%n; call connect(r,k,j,1,3)
         do i=12,20
            call put_chip(r,g_bridge,i,15); call connect(r,j,r%n,1,3,bend=1)
         enddo
      case(2)
         call put_chip(r,g_key,8,14)
         call put_chip(r,g_not,12,7); call connect(r,1,2)
         call put_chip(r,g_beam,18,6,9,rot=1); call connect(r,2,3,1,2)
         do i=11,14
            call add_part(b,component(0,1,i,13))
         enddo
      case(3)
         call add_part(b,component(0,core,6,14)); call add_part(b,component(0,socket,10,14))
         do i=13,16
            call add_part(b,component(0,1,i,13))
         enddo
         call put_chip(r,g_plate,10,14); call put_chip(r,g_key,14,12)
         call put_chip(r,g_and,18,6); call connect(r,1,3); call connect(r,2,3,2,2)
         call gate(3,20)
      case(4)
         do i=7,17
            call add_part(b,component(0,1,i,12))
         enddo
         call put_chip(r,g_key,8,11); call put_chip(r,g_key,16,14)
         call put_chip(r,g_or,18,8); call connect(r,1,3); call connect(r,2,3,2,2)
         call gate(3,20)
      case(6)
         call put_chip(r,g_plate,7,14); call put_chip(r,g_plate,14,14)
         call put_chip(r,g_sr,11,6); call connect(r,1,3); call connect(r,2,3,2,2)
         call gate(3,19)
         call put_chip(r,g_lamp,14,10); call connect(r,2,r%n,1,2)
      case(7)
         call put_chip(r,g_clock,9,6,156,94)
         call put_chip(r,g_not,13,6); call connect(r,1,2)
         call put_chip(r,g_lamp,13,10); call connect(r,2,3,1,3)
         do i=13,18
            call put_chip(r,g_spike,i,14); call connect(r,1,r%n,1,2,bend=1)
         enddo
         call put_chip(r,g_beam,17,6,8,rot=1); call connect(r,1,r%n,1,2)
      case(8)
         call put_chip(r,g_key,6,14); call put_chip(r,g_key,10,14)
         call put_chip(r,g_plate,14,14); call put_chip(r,g_sr,14,9)
         call connect(r,3,4)
         call put_chip(r,g_and,12,5,3)
         call connect(r,1,5); call connect(r,2,5,2,2); call connect(r,4,5,3,3)
         call gate(5,17)
         call put_chip(r,g_clock,23,5,180,110)
         call put_chip(r,g_beam,21,6,9,rot=1); call connect(r,r%n-1,r%n,1,2)
         call put_chip(r,g_exit,2,7); call connect(r,5,r%n,1,3)
      end select
      call put_chip(r,g_card,4,7)
      call put_chip(r,g_lamp,4,4); call connect(r,r%n-1,r%n,1,4)
      if(id==5.or.id==6) then
         b%obj(:b%n)%x=31-b%obj(:b%n)%x
         r%c(:r%n)%x=31-r%c(:r%n)%x
      endif
    end associate
  contains
    subroutine gate(source,x)
      integer source,x,y
      associate(r=>b%wiring)
        do y=merge(11,10,id==8),14
           call put_chip(r,g_door,x,y)
           call connect(r,source,r%n,1,3)
        enddo
        call put_chip(r,g_lamp,x,8); call connect(r,source,r%n,1,3)
      end associate
    end subroutine
  end subroutine
  ! Record only ordinary controller inputs. Replay again before offering H.
  subroutine works_demo(p,id)
    type(page) p
    integer id,t,m,s,i,x
    logical pressed(p%plan%wiring%n),hop
    character(900) keys
    call install_layout(p%plan); call begin_tape
    pressed=.false.
    do t=1,len(keys)
       m=merge(0,2,id==5.or.id==6)
       x=merge(32*tile-px,px,m==0)
       if(id==7.and.t<=15) m=1
       hop=x>=21*tile+160.and.x<26*tile
       if(id==4) hop=x>=24*tile+100.and.x<29*tile
       if(id==8) hop=x>=22*tile+110.and.x<27*tile
       if(id==2) hop=hop.or.(px>=9*tile.and.px<14*tile)
       if(id==3) hop=hop.or.(px>=9*tile+48.and.px<15*tile)
       if(id==4) hop=hop.or.(x>=5*tile.and.x<10*tile).or.(x>=12*tile.and.x<17*tile)
       if(id==6) hop=hop.or.(x>=12*tile.and.x<17*tile)
       if(id==8.and.t>=177) then
          m=merge(0,1,t>=270); hop=t>=270.and.t<310
       endif
       if(hop) m=m+4
       do i=1,rack%n
          if(rack%c(i)%k/=g_key.or.pressed(i)) cycle
          if(id==5.and.i==2) cycle
          if(within_reach(rack%c(i))) then
             pressed(i)=.true.; m=m+8; exit
          endif
       enddo
       keys(t:t)=alphabet(m+1:m+1); call advance(m,s)
       if(dead/=0.or.won/=0) exit
    enddo
    if(won==0) return
    p%computer%keys=keys(:t)
    if(.not.check_route(p%plan,p%computer)) p%computer=input_run()
  end subroutine
end module
