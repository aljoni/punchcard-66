! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
module display
  use lab
  implicit none
contains
  include 'monitor.inc'
  subroutine option(x,y,w,n,txt)
    integer x,y,w,n
    character(*) txt
    call region(700+n,x,y,w,17)
    if(cursor==n) then
       call soft(x,y,w,17,orange)
       call stamp(x+8,y+5,'>',1,ink)
       call stamp(x+23,y+5,txt,1,ink)
       call stamp(x+w-58,y+5,cap(ctx_nav,5,8),1,ink)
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
    call panel_box(15,169,287,104,steelc,deep,ink)
    main='START MACHINE'
    if(unlocked>1) main='CONTINUE  /  BAY '//two(unlocked)
    if(finished) main='PLAY AGAIN'
    call option(20,172,277,1,main)
    call option(20,188,277,2,'BAY SELECT')
    call option(20,204,277,3,'CUSTOM DECKS')
    call option(20,220,277,4,'DECK DESIGNER')
    call option(20,236,277,5,'OPERATOR GUIDE')
    call option(20,252,277,6,'SHUT DOWN')
    call box(308,238,204,50,ink)
    if(pad_hints())then
       call keycap(2000,314,5,191,cap(ctx_nav,8,5)//'  MUSIC HALL',mint,hgt=20)
    else
       call keycap(2000,314,5,191,'H  MUSIC HALL',mint,hgt=20)
    endif
    if(pad_hints())then
       call keycap(1900,314,240,191,cap(ctx_nav,11,8)//'  PAPER PROGRAMMING',orange,hgt=21)
       call keycap(works,314,263,99,cap(ctx_nav,10,8)//' LOGIC',gold,hgt=20)
       call keycap(1600,416,263,89,cap(ctx_nav,9,5)//' SETTINGS',teal,hgt=20)
       call box(0,274,302,14,ink)
       call stamp(20,277,'MOVE / SELECT   '//cap(ctx_nav,12,7)//' GUIDE   LB SOUND',1,mint)
       return
    endif
    call keycap(1900,314,240,191,'B  PAPER PROGRAMMING',orange,'EIGHT BAYS WITH CARDS AND TAPE',21)
    call keycap(works,314,263,99,'L LOGIC WORKS',gold,'PLAY EIGHT NEW BAYS',20)
    call keycap(1600,416,263,89,'F2 SETTINGS',teal,'DISPLAY AND SCALING',20)
    call box(0,274,302,14,ink)
    call stamp(20,277,'UP / DOWN   SELECT',1,frost)
    call stamp(192,277,merge('M   SOUND ON ','M   SOUND OFF',mute==0),1,peach)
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
    call region(820,33,243,95,20)
    call stamp(41,250,cap(ctx_nav,6,8)//' BACK',1,frost)
  end subroutine
  subroutine index_screen
    integer i,x,y,c
    call racks(clock60,1)
    call banner('BAY SELECT')
    do i=1,nroom
       x=40+mod(i-1,4)*110; y=67+(i-1)/4*48
       if(i<=unlocked) call region(800+i,x,y,101,40)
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
    call stamp(306,250,'PICK   '//cue(ctx_nav,5)//' RUN',1,mint)
  end subroutine
  subroutine guide_screen
    integer i,y
    character(48) line_text
    character(48),parameter :: instructions(8)=[character(48) :: &
       'MOVE WITH ARROWS OR A / D. HOLD FOR A HIGH JUMP.',&
       'THE KEY CARD POWERS A. SWAP A / B IN MIDAIR.',&
       'WALK INTO CORES TO PARK THEM ON GOLD SOCKETS.',&
       'TOUCH ALL PURPLE RELAYS TO DISABLE THE BEAMS.',&
       'HOLD TO REWIND UP TO 15 SECONDS OF MEMORY.',&
       'WATCH A SOLUTION. PRESS H AGAIN TO RETURN.',&
       'HOLD 0.75 S TO RESET. ESC PAUSES. M SOUND.',&
       'GRAB A BONUS TUBE AND EXIT TO BANK IT.']
    character(12),parameter :: keys(8)=[character(12) :: 'SPACE / W','E / X','PUSH','RELAYS','Z','H','R','TUBES']
    call racks(clock60,2)
    call banner('OPERATOR GUIDE')
    if(adapted(ctx_play))then
       call stamp(41,65,'28 BAYS    '//cap(ctx_play,5,8)//' PAPER    '//cap(ctx_play,7,8)//' PAUSE    '//&
            cap(ctx_play,12,8)//' SOUND',1,mint)
    else
    call stamp(41,65,'28 BAYS   B FOR PAPER PROGRAMMING AND YOUR BAG   F5 TESTS YOUR BAY.',1,mint)
    endif
    do i=1,8
       y=83+19*(i-1)
       call soft(41,y,85,15,slate)
       line_text=keys(i)
       if(adapted(ctx_play))then
          select case(i)
          case(1)
             line_text=cue(ctx_play,3)
          case(2)
             line_text=cue(ctx_play,4)
          case(5:7)
             line_text=cue(ctx_play,merge(i+1,10,i==5))
             if(i==6)line_text=cue(ctx_play,9)
          end select
       endif
       call center(83,y+4,trim(short(line_text,12)),1,peach)
       line_text=instructions(i)
       if(fx_mono)then
          if(i==2)line_text='THE CARD POWERS A. SWAP A / B IN MIDAIR.'
          if(i==3)line_text='PUSH CORES ONTO SOCKETS MARKED WITH AN ARROW.'
          if(i==4)line_text='TOUCH ALL LIGHTNING RELAYS TO DISABLE BEAMS.'
       endif
       if(adapted(ctx_play))then
          if(i==1)line_text='MOVE LEFT OR RIGHT. HOLD JUMP FOR HEIGHT.'
          if(i==5.and.tuning(14)>0)line_text='TAP TO REWIND. TAP AGAIN TO RESUME.'
          if(i==6)line_text='WATCH A SOLUTION. BACK RETURNS TO YOUR RUN.'
          if(i==7)line_text='HOLD 0.75 SECONDS TO RESTART THIS BAY.'
       endif
       call stamp(139,y+4,line_text,1,milk)
    enddo
    call stamp(41,250,'RAILS AND LIFTS / JUMP UP THROUGH THEM',1,ice)
    if(fx_mono)then
       call stamp(292,250,'AVOID CURRENT AND LIVE BEAMS',1,gold)
    else
       call stamp(292,250,'RED CURRENT AND BEAMS ARE LIVE',1,gold)
    endif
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
    call option(142,190,228,5,merge('LEAVE BAY   ','TITLE SCREEN',custom))
    if(custom.and.job%collection.and..not.testing) then
       call keycap(skip_bay,142,211,228,merge(short(cue(ctx_nav,11),8),'K       ',pad_hints())//' SKIP BAY / NO CREDIT',rust,hgt=19)
       return
    endif
    if(pad_hints())then
       call center(256,219,cap(ctx_nav,6,8)//' RESUME    '//cap(ctx_nav,9,8)//' SETTINGS',1,mint)
       return
    endif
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
    if(pad_hints())then
       call center(256,201,cap(ctx_nav,5,8)//' NEXT   '//cap(ctx_nav,10,8)//' RETRY   '//cap(ctx_nav,6,8)//' MENU',1,mint)
    else
    call stamp(118,201,merge('ENTER   NEXT BAY','ENTER   FINALE  ',room<nroom),1,mint)
    call stamp(241,201,'R   RETRY',1,paper)
    call stamp(322,201,'ESC   MENU',1,paper)
    endif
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
  subroutine screen_options
    character(18),parameter :: label(6)=[character(18)::'DISPLAY MODE','WINDOW / MODE','GAME RESOLUTION',&
         'EDITOR RESOLUTION','EDITOR UI SIZE','PRESENTATION']
    character(18),parameter :: preset(7)=[character(18)::'512 X 288 CLASSIC','768 X 432','1024 X 576',&
         '1280 X 720','1920 X 1080','NATIVE','AUTO']
    character(18),parameter :: modes(3)=[character(18)::'WINDOWED','BORDERLESS','FULLSCREEN']
    character(18),parameter :: ratio(3)=[character(18)::'KEEP ASPECT','INTEGER FIT','STRETCH']
    character(18),parameter :: ui(6)=[character(18)::'AUTO','100%','125%','150%','200%','300%']
    character(18) value(6)
    integer i,y,c
    nports=0; focus=0
    if(preview_mode) then
       dock_x=extra_x/2; dock_y=extra_y/2
       call panel_box(77,91,358,106,steelc,deep,ink)
       call center(256,107,'KEEP THIS DISPLAY?',2,milk)
       call center(256,134,'RESTORING PREVIOUS SETTINGS IN '//num(remaining_s)//' S',1,peach)
       call keycap(1602,95,156,157,'ESC  REVERT',blue,hgt=24)
       call keycap(1601,261,156,155,'ENTER  KEEP',mint,hgt=24)
       dock_x=0; dock_y=0
       return
    endif
    call racks(clock60,2)
    call panel_box(25,12,462,262,steelc,deep,ink)
    call box(28,15,456,33,paper)
    call stamp(41,25,'SETTINGS',2,ink)
    if(pad_hints())then
       call keycap(1606,155,20,145,cap(ctx_nav,10,8)//' INPUT',teal,hgt=24)
       call keycap(1605,307,20,166,cap(ctx_nav,11,8)//' DISPLAY LAB',orange,hgt=24)
    else
    call keycap(1606,155,20,145,'F4  INPUT',teal,hgt=24)
    call keycap(1605,307,20,166,'F3  VISUAL EFFECTS',orange,hgt=24)
    endif
    value=[modes(proposal(1)),preset(proposal(2)),preset(proposal(3)),preset(proposal(4)),&
         ui(proposal(5)),ratio(proposal(6))]
    do i=1,6
       y=54+24*(i-1); c=merge(orange,blue,i==display_row)
       call box(38,y,436,21,slate)
       call box(38,y,4,21,c)
       call stamp(54,y+7,label(i),1,merge(lemon,milk,i==display_row))
       call keycap(1610+i,233,y,30,'<',c,hgt=21)
       call keycap(1620+i,265,y,175,value(i),deep,hgt=21)
       call keycap(1620+i,442,y,32,'>',c,hgt=21)
    enddo
    if(pad_hints().and.index(display_note,'ARROWS')==1)then
       call center(256,206,'ADJUST    '//cap(ctx_nav,5,8)//' APPLY   '//cap(ctx_nav,6,8)//' CANCEL   LB AUTO',1,mint)
    else
       call center(256,206,display_note,1,ice)
    endif
    call keycap(1603,38,225,128,'AUTO SETUP',teal,hgt=29)
    call keycap(1602,171,225,119,'CANCEL',blue,hgt=29)
    call keycap(1601,295,225,179,'APPLY AND PREVIEW',mint,hgt=29)
  end subroutine
  subroutine reset_strip
    integer x,y,i
    ! Replace the hint line only. Keep the robot and rewind gauge visible.
    x=(sw-512)/2; y=sh-15
    call box(0,y-6,sw,20,ink)
    call stamp(x+11,y,'HOLD '//cap(merge(ctx_bench,ctx_play,live),merge(17,10,live),4)//' RESET',1,peach)
    call frame(x+111,y-2,274,11,steelc)
    call box(x+113,y,270,7,slate)
    call box(x+113,y,max(1,270*reset_percent/100),7,orange)
    do i=1,17
       call box(x+112+15*i,y,1,7,ink)
    enddo
    call stamp(x+399,y,'RELEASE TO CANCEL',1,milk)
  end subroutine
  subroutine paint
    if(.not.associated(pic))pic=>classic
    nports=0; tooltip=''
    if(paper_open)then
       call paper_screen;return
    endif
    if(settings_open.and..not.preview_mode) then
       if(lab_open)then
          call display_lab
       else
          call screen_options
       endif
       return
    endif
    select case(view)
    case(music_hall,studio_mix,smf_view)
       call music_screen
    case(solver_view)
       call search_screen
    case(studio_home)
       call home_screen
    case(catalogue)
       call templates_screen
    case(workbench)
       if(atlas_open)then
          call draw_atlas
       else if(patching_mode) then
          call patch_console
       else
          call bench_screen
       endif
    case(works_menu)
       call campaign_list
    case(patch_menu)
       call patch_catalogue
    case(library)
       call library_screen
    case(binder)
       call book_screen
    case(details)
       call form_screen
    case(designer_help)
       call help_screen
    case(custom_end)
       call racks(clock60,3); call result_screen
    case(title)
       call front
    case(index_view)
       call index_screen
    case(guide)
       call guide_screen
    case(running,paused,cleared)
       call level
       if(view==paused) call pause_screen
       if(view==cleared) then
          if(custom) then
             call result_screen
          else
             call clear_screen
             call region(821,100,185,136,31)
          endif
       endif
    case(ending)
       call finale
    end select
    dock_x=0; dock_y=0
    if(failed_save.and.view/=cleared.and..not.(atlas_open.and.view==workbench)) then
       if(view==running) then
          call box(0,263,365,22,ink)
          call stamp(8,271,files%message,1,peach)
       else
          call box(0,266,512,22,ink)
          call center(256,273,files%message,1,peach)
       endif
    endif
    call messages
    if(reset_percent>0.and.reset_allowed())call reset_strip
    if(preview_mode)call screen_options
    if(notice>0) then
       call soft(195,34,122,21,ink)
       call center(256,41,merge('SOUND ON ','SOUND OFF',mute==0),1,gold)
    endif
  end subroutine
end module
