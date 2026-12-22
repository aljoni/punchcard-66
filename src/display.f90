! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
module display
  use playfield
  implicit none
contains
  subroutine option(x,y,w,n,txt)
    integer x,y,w,n
    character(*) txt
    if(cursor==n) then
       call soft(x,y,w,17,orange)
       call stamp(x+8,y+5,'>',1,ink)
       call stamp(x+23,y+5,txt,1,ink)
       call stamp(x+w-39,y+5,'ENTER',1,ink)
    else
       call stamp(x+23,y+5,txt,1,paper)
    endif
  end subroutine
  subroutine logo(x,y)
    integer x,y,i,j,k
    call box(x+4,y+5,278,144,ink)
    call box(x,y+2,278,142,sand)
    call box(x,y,278,142,paper)
    call box(x,y,261,2,milk)
    do i=0,16
       call box(x+261+i,y,i+1,1,ink)
    enddo
    do i=0,42
       do j=0,2
          if(mod(i*i+7*j+i*2,11)<5) call box(x+10+6*i,y+116+j*7,3,5,deep)
       enddo
    enddo
    call stamp(x+13,y+7,'FIELD ENGINEERING    /    FORM 066',1,brown)
    call box(x+228,y+8,30,5,orange)
    call box(x+12,y+109,255,1,sand)
    do k=4,0,-1
       call stamp(x+15+k,y+21,'PUNCH',8,ink)
       call stamp(x+15+k,y+21+1,'PUNCH',8,ink)
       call stamp(x+15+k,y+21+2,'PUNCH',8,ink)
       call stamp(x+15+k,y+21+3,'PUNCH',8,ink)
    enddo
    ! Compress the letterpress block vertically, including its ink spread.
    do i=0,38
       pic(x+12:x+263,y+21+i)=pic(x+12:x+263,y+21+i*3/2)
    enddo
    call box(x+12,y+60,257,30,paper)
    do k=3,0,-1
       call stamp(x+15+k,y+66,'CARD',6,ink)
       call stamp(x+15+k,y+66+1,'CARD',6,ink)
       call stamp(x+157+k,y+66,"'66",6,rust)
       call stamp(x+157+k,y+67,"'66",6,rust)
    enddo
  end subroutine
  subroutine front
    character(24) main
    call racks(clock60,1)
    call console(clock60)
    call logo(19,17)
    call panel_box(20,174,276,88,steelc,deep,ink)
    main='START MACHINE'
    if(unlocked>1) main='CONTINUE  /  BAY '//two(unlocked)
    if(finished) main='PLAY AGAIN'
    call option(26,179,264,1,main)
    call option(26,199,264,2,'BAY SELECT')
    call option(26,219,264,3,'OPERATOR GUIDE')
    call option(26,239,264,4,'SHUT DOWN')
    call box(0,267,298,21,ink)
    call stamp(20,274,'UP / DOWN   SELECT',1,frost)
    call stamp(192,274,merge('M   SOUND ON ','M   SOUND OFF',mute==0),1,peach)
  end subroutine
  subroutine overlay
    integer i,j
    do j=0,287
       do i=0,511
          pic(i,j)=mix(pic(i,j),ink,160)
       enddo
    enddo
  end subroutine
  subroutine banner(txt)
    character(*) txt
    call panel_box(24,17,464,254,frost,deep,ink)
    call box(26,21,460,35,paper)
    call stamp(42,31,txt,2,ink)
    call stud(473,38,brown)
    call box(39,239,433,1,blue)
    call stamp(41,250,'ESC   BACK',1,frost)
  end subroutine
  subroutine index_screen
    integer i,x,y,c
    call racks(clock60,1)
    call banner('BAY SELECT')
    do i=1,nroom
       x=40+mod(i-1,4)*110; y=67+(i-1)/4*48
       c=merge(blue,slate,i<=unlocked)
       if(sel==i) c=orange
       call soft(x,y,101,40,c)
       if(i==sel) call frame(x-2,y-2,105,44,peach)
       call stamp(x+7,y+6,two(i),2,merge(ink,paper,i==sel.or.i>unlocked))
       if(bottles(i)>0) call valve(x+87,y+13)
       if(i>unlocked) call stamp(x+8,y+26,'OFFLINE',1,frost)
       if(i<=unlocked.and.bests(i)==0) call stamp(x+8,y+26,'READY',1,merge(ink,mint,i==sel))
       if(bests(i)>0) call stamp(x+8,y+26,watch(bests(i)),1,merge(ink,ice,i==sel))
    enddo
    call stamp(41,219,label,1,milk)
    call stamp(343,219,'TUBES   '//two(sum(bottles))//' / 12',1,gold)
    call stamp(306,250,'ARROWS   PICK    ENTER   RUN',1,mint)
  end subroutine
  subroutine guide_screen
    integer i,y
    character(48),parameter :: instructions(8)=[character(48) :: &
       'MOVE WITH ARROWS OR A / D. HOLD FOR A HIGH JUMP.',&
       'THE GOLD CARD POWERS A. SWAP A / B IN MIDAIR.',&
       'WALK INTO CORES TO PARK THEM ON GOLD SOCKETS.',&
       'TOUCH ALL PURPLE RELAYS TO DISABLE THE BEAMS.',&
       'HOLD TO REWIND UP TO 15 SECONDS OF MEMORY.',&
       'WATCH A SOLUTION. PRESS H AGAIN TO RETURN.',&
       'RESTART THE BAY. ESC PAUSES. M TOGGLES SOUND.',&
       'GRAB A BONUS TUBE AND EXIT TO BANK IT.']
    character(12),parameter :: keys(8)=[character(12) :: 'SPACE / W','E / X','PUSH','RELAYS','Z','H','R','TUBES']
    call racks(clock60,2)
    call banner('OPERATOR GUIDE')
    call stamp(41,65,'REPAIR ALL 12 BAYS. POWER EACH CIRCUIT AND REACH THE GREEN EXIT.',1,mint)
    do i=1,8
       y=83+19*(i-1)
       call soft(41,y,85,15,slate)
       call center(83,y+4,keys(i),1,peach)
       call stamp(139,y+4,instructions(i),1,milk)
    enddo
    call stamp(292,250,'RED CURRENT AND BEAMS ARE LIVE',1,gold)
  end subroutine
  subroutine pause_screen
    call overlay
    call panel_box(130,52,252,185,steelc,deep,ink)
    call center(256,66,'ON HOLD',2,milk)
    call center(256,91,'BAY '//two(room)//' / '//trim(label),1,peach)
    call option(142,110,228,1,'RESUME')
    call option(142,130,228,2,'RESTART BAY')
    call option(142,150,228,3,'OPERATOR GUIDE')
    call option(142,170,228,4,'WATCH SOLUTION')
    call option(142,190,228,5,'TITLE SCREEN')
    call center(256,219,merge('M   SOUND ON ','M   SOUND OFF',mute==0),1,frost)
  end subroutine
  subroutine clear_screen
    call overlay
    call panel_box(100,63,312,164,milk,paper,sand)
    call box(106,70,300,31,teal)
    call center(256,78,'BAY '//two(room)//' ONLINE',2,milk)
    call bot(150,183,2,1,4,clock60,mint)
    call stamp(197,118,'TIME   '//watch(elapsed),1,ink)
    call stamp(197,135,'BEST   '//watch(bests(room)),1,ink)
    if(personal_best) call stamp(308,135,'NEW BEST',1,rust)
    call valve(202,161)
    call stamp(217,158,merge('TUBE SECURED','TUBE MISSED ',tube==1),1,brown)
    call box(106,190,300,29,ink)
    call stamp(118,201,merge('ENTER   NEXT BAY','ENTER   FINALE  ',room<nroom),1,mint)
    call stamp(241,201,'R   RETRY',1,paper)
    call stamp(322,201,'ESC   MENU',1,paper)
    if(failed_save) call center(256,236,'PROGRESS COULD NOT BE SAVED',1,peach)
  end subroutine
  subroutine finale
    integer i,x,y
    call racks(clock60,3)
    call overlay
    do i=1,78
       x=mod(i*137+clock60/(1+mod(i,4)),512)
       y=mod(i*51+clock60/(1+mod(i,3)),288)
       call box(x,y,2,3,merge(orange,mint,mod(i,2)==1))
    enddo
    call panel_box(56,38,400,89,milk,paper,sand)
    call center(256,51,'MAINFRAME ONLINE',3,ink)
    call center(256,84,'ALL 12 BAYS RESTORED   /   '//two(sum(bottles))//' OF 12 TUBES',1,brown)
    call center(256,106,merge('PERFECT RESTORATION','JOB 066 COMPLETE   ',sum(bottles)==12),1,rust)
    call glow(256,183,59,mint,55)
    call bot(256,222,3,1,4,clock60,mint)
    call center(147,172,'PROGRAMMED',1,paper)
    call center(147,190,'IN FORTRAN',2,mint)
    call center(365,172,'PERSONAL BESTS',1,paper)
    call center(365,190,watch(sum(bests)),2,gold)
    call box(0,239,512,49,ink)
    call center(256,249,'ENTER   BAY SELECT       ESC   TITLE SCREEN',1,ice)
    call center(256,269,"PUNCHCARD '66   /   END OF JOB",1,frost)
  end subroutine
  subroutine paint
    select case(view)
    case(title)
       call front
    case(index_view)
       call index_screen
    case(guide)
       call guide_screen
    case(running,paused,cleared)
       call level
       if(view==paused) call pause_screen
       if(view==cleared) call clear_screen
    case(ending)
       call finale
    end select
    if(failed_save.and.view/=cleared) then
       if(view==running) then
          call box(0,263,365,22,ink)
          call stamp(8,271,files%message,1,peach)
       else
          call box(0,266,512,22,ink)
          call center(256,273,files%message,1,peach)
       endif
    endif
    if(notice>0) then
       call soft(195,34,122,21,ink)
       call center(256,41,merge('SOUND ON ','SOUND OFF',mute==0),1,gold)
    endif
  end subroutine
end module
