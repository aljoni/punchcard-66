! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! A resizable operator's desk. Buttons register the same rectangles that
! were drawn, so input, letterboxing and keyboard navigation stay aligned.
module workstation
  use playfield
  use studio_controls
  implicit none
  character(10),parameter :: arrows(4)=[character(10)::'RIGHT','UP','LEFT','DOWN']
contains
  include 'stock_screen.inc'
  include 'mix_panel.inc'
  function short(s,n) result(t)
    character(*) s
    integer n
    character(n) t
    t=shown(s)
    if(len_trim(shown(s))>n) t(n-1:)='..'
  end function
  subroutine keycap(id,x,y,w,t,c,help,hgt)
    integer id,x,y,w,c,h,fg,bg
    integer,optional :: hgt
    character(*) t
    character(*),optional :: help
    logical hot
    h=16; if(present(hgt)) h=hgt
    call region(id,x,y,w,h)
    hot=merge(focus==nports,inside(x,y,w,h),key_mode)
    bg=c; fg=milk
    if(any(c==[mint,orange,peach,gold,paper,ice,sky,lilac])) fg=ink
    if(hot) then
       if(present(help)) tooltip=help
       bg=ice; fg=ink
    endif
    call soft(x,y+1,w,h,ink)
    call soft(x,y,w,h-1,bg)
    call box(x+2,y,w-4,1,mix(bg,milk,54))
    call center(x+w/2,y+(h-8)/2,t,1,fg)
  end subroutine
  subroutine nameplate(t)
    character(*) t
    integer i
    call racks(clock60,3)
    call panel_box(7,6,498,274,steelc,deep,ink)
    call box(10,9,492,31,paper)
    call stamp(21,17,t,2,ink)
    do i=0,merge(-1,10,view==library)
       call box(327+i*8,15,4,merge(14,6,mod(i,3)==0),brown)
    enddo
    call stud(489,24,brown)
    call keycap(go_back,425,15,54,'< BACK',rust,'ESC / RETURN',19)
  end subroutine
  subroutine lamp(x,y,c)
    integer x,y,c
    call disk(x,y,5,ink); call disk(x,y,3,c)
    call box(x-1,y-2,2,1,milk)
  end subroutine
  subroutine preview(b,x,y,w,h,editing)
    type(layout) b
    integer x,y,w,h,u,v,ix,iy,z,base,top,i,j,screenw
    logical editing
    integer,save :: under(0:511,0:287),image(0:1023,0:223)
    if(b%wiring%wide)then
       call survey_window(b,x,y,w,h,editing)
       return
    endif
    under=pic(:511,:287)
    if(.not.live)then
       if(editing)then
          call prepare_desk
       else
          call install_layout(b)
       endif
    endif
    if(memory_error)return
    previewing=.true.
    screenw=b%width*16
    do i=0,(screenw-1)/512
       scrollx=i*512
       call level
       if(.not.editing.or..not.patching_mode) call loom(8-scrollx,8,16,2,0)
       image(scrollx:scrollx+511,:)=pic(:511,32:255)
    enddo
    previewing=.false.; scrollx=0
    pic(:511,:287)=under
    z=zoom; base=panx*16; top=(pany-2)*16
    do j=0,h-1
       iy=merge(top+(j*16+8)/z,(j*224+112)/h,editing)
       do i=0,w-1
          ix=merge(base+(i*16+8)/z,(i*screenw+screenw/2)/w,editing)
          pic(x+i,y+j)=deep
          if(ix>=0.and.iy>=0.and.ix<screenw.and.iy<224) pic(x+i,y+j)=image(ix,iy)
       enddo
    enddo
    call frame(x-1,y-1,w+2,h+2,steelc)
  end subroutine
  ! Draw the visible patches only, reusing a single classic surface.
  subroutine survey_window(b,x,y,w,h,editing)
    type(layout)b
    integer x,y,w,h,tx0,ty0,dx,dy,a,c,i,j,oldw,oldh,wide,tall
    integer,pointer,contiguous::backing(:,:)
    integer,target,save::scene(0:511,0:287)
    logical editing
    if(.not.live)then
       if(editing)then
          call prepare_desk
       else
          call install_layout(b)
       endif
    endif
    if(memory_error)return
    tx0=panx;ty0=pany
    if(.not.editing)then
       tx0=0;ty0=2
       if(has_unit)then
          tx0=cell_of(sx)-6;ty0=cell_of(sy)-10
       else if(rack%n>0)then
          tx0=rack%c(1)%x-4;ty0=rack%c(1)%y-6
       else if(b%n>0)then
          tx0=b%obj(1)%x-4;ty0=b%obj(1)%y-6
       endif
    endif
    wide=merge(zoom*32,w,editing);tall=merge(zoom*14,h,editing)
    backing=>pic;oldw=sw;oldh=sh
    pic=>scene;sw=512;sh=288;previewing=.true.
    do dy=0,h-1,tall
       do dx=0,w-1,wide
          scrollx=16*(tx0+32*(dx/wide));scrolly=16*(ty0+14*(dy/tall)-2)
          call level
          if(.not.editing.or..not.patching_mode)call loom(8-scrollx,8-scrolly,16,2,0)
          do j=0,min(tall,h-dy)-1
             c=32+(j*224+112)/tall
             do i=0,min(wide,w-dx)-1
                a=(i*512+256)/wide
                backing(x+dx+i,y+dy+j)=scene(a,c)
             enddo
          enddo
       enddo
    enddo
    pic=>backing;sw=oldw;sh=oldh;previewing=.false.;scrollx=0;scrolly=0
    call frame(x-1,y-1,w+2,h+2,steelc)
  end subroutine
  subroutine symbol(k,x,y)
    integer k,x,y,d
    select case(k)
    case(1:5)
       call platform(x-8,y-6,16,k)
    case(flag_part)
       call flag_icon(x-3,y-8,.false.)
    case(robot)
       call bot(x,y+10,1,1,0,clock60,mint)
    case(outlet)
       call frame(x-7,y-9,15,18,frost); call box(x-5,y-7,11,16,ink)
       call box(x-4,y-6,9,3,red); call box(x-3,y+2,7,1,steelc)
    case(punch)
       call card(x,y,1)
    case(bonus)
       call valve(x,y)
    case(core)
       call soft(x-8,y-8,17,17,brown); call frame(x-7,y-7,15,15,gold)
       call box(x-5,y-5,11,11,ink)
       do d=-3,3,3
          call box(x+d,y-4,2,9,gold)
       enddo
    case(socket)
       call box(x-8,y+6,17,3,gold)
       do d=-1,1
          call line(x-5,y-4+d,x,y+1+d,lemon); call line(x,y+1+d,x+5,y-4+d,lemon)
       enddo
    case(switch)
       call soft(x-7,y-8,15,17,plum); call frame(x-7,y-8,15,17,lilac)
       do d=0,2
          call line(x+d,y-6,x-4+d,y,milk); call line(x-d,y+6,x+4-d,y,milk)
       enddo
    case(laser)
       call box(x-1,y-7,3,14,red); call box(x,y-7,1,14,peach)
       call box(x-6,y-9,13,4,steelc); call box(x-6,y+6,13,4,steelc)
    case(car)
       call box(x-9,y-4,19,9,sea); call box(x-9,y-4,19,3,sky)
       call box(x-6,y+5,4,3,ice); call box(x+3,y+5,4,3,ice)
    case(15)
       call lamp(x,y,mint); call glow(x,y,9,mint,58)
    case(16)
       call reel(x,y,9,clock60,1,frost,blue,ink)
    end select
  end subroutine
  subroutine palette
    integer i,k,x,y,c
    character(13) t
    call panel_box(398,26,109,192,blue,slate,ink)
    call stamp(405,32,'PARTS',1,ice); call leds(449,32,8,clock60,mint)
    do i=1,16
       x=402+mod(i-1,4)*26; y=45+(i-1)/4*27
       c=merge(orange,deep,tool==i)
       call keycap(100+i,x,y,24,'',c,trim(part(i))//' / '//tip(i),26)
       if(inside(x,y,24,26)) call frame(x,y,24,25,ice)
       if(inside(x,y,24,26)) then
          call box(x+1,y+1,22,23,blue)
          tooltip=trim(part(i))//' / '//trim(tip(i))
       endif
       select case(i)
       case(1:5)
          c=paper
       case(6:9)
          c=gold
       case(10:14)
          c=mint
       case default
          c=lilac
       end select
       call box(x+6,y+24,12,1,c)
       if(tool==i) call frame(x,y,24,25,lemon)
       call symbol(i,x+12,y+12)
    enddo
    t='SELECT'
    if((tool>0.and.tool<=16).or.tool==flag_part) t=part(tool)
    if(tool==picker) t='PICK PART'
    if(tool==eraser) t='ERASE'
    call center(452,157,t,1,lemon)
    call keycap(100,402,171,50,'SELECT',merge(mint,blue,tool==0),'V / DRAG A BOX OR MOVE PARTS. SHIFT ADDS.')
    call keycap(118,454,171,48,'PICK',merge(mint,blue,tool==picker),'I / SAMPLE A PART FROM THE BAY')
    call keycap(119,454,190,48,'FLAG',merge(mint,teal,tool==flag_part),tip(flag_part),21)
    call keycap(117,402,190,50,'ERASE',merge(orange,rust,tool==eraser),'E / DRAG TO ERASE OR HOLD THE RIGHT MOUSE BUTTON',21)
  end subroutine
  subroutine wire(x,y,u,v,c)
    integer x,y,u,v,c,i,n,j,k
    n=max(abs(x-u),abs(y-v),1)
    if(max(x,u)<8.or.min(x,u)>=8+cw.or.max(y,v)<46.or.min(y,v)>=46+chh)return
    do i=max(0,-x,x-sw,-y,y-sh),n-max(0,-u,u-sw,-v,v-sh),4
       j=x+int(int(u-x,8)*i/n); k=y+int(int(v-y,8)*i/n)
       if(j>=8.and.j<7+cw.and.k>=46.and.k<45+chh) call box(j,k,2,2,c)
    enddo
  end subroutine
  subroutine draw_canvas
    integer i,j,k,x,y,u,v,z,c,a,b,w,h
    type(component) ghost
    call preview(board,8,46,cw,chh,.true.)
    z=zoom
    if(grid_on) then
       do y=46,45+chh
          do x=8,7+cw
             if(mod(x-8,z)==0.or.mod(y-46,z)==0) pic(x,y)=mix(pic(x,y),frost,38)
          enddo
       enddo
       do x=8,7+cw,z
          do y=46,45+chh,z
             call dot(x,y,frost)
          enddo
       enddo
    endif
    if(tutorial==1) then
       call frame(8+(11-panx)*z,46+(15-pany)*z,6*z,z,lemon)
    else if(tutorial==2) then
       call frame(8+(14-panx)*z,46+(14-pany)*z,z,z,lemon)
    endif
    do i=1,board%n
       associate(p=>board%obj(i))
         x=8+(p%x-panx)*z; y=46+(p%y-pany)*z; k=p%k
         if(.not.diagram.and.k/=car.and..not.marks(i))cycle
         w=merge(1,p%w,k==laser)*z; h=merge(p%w,1,k==laser)*z
         if(k==car) then
            u=x+p%travel*ud(p%d)*z; v=y+p%travel*vd(p%d)*z
            call wire(x+w/2,y+z/2,u+w/2,v+z/2,sky)
            call frame(x,y,w,z,sky); call frame(u,v,w,z,sky)
         endif
         if(diagram) then
            if(k==switch.or.k==core.or.k==punch)then
            do j=1,board%n
               associate(q=>board%obj(j))
                 if(.not.((k==switch.and.q%k==laser).or.(k==core.and.q%k==socket).or.&
                      (k==punch.and.(q%k==2.or.q%k==3)))) cycle
                 u=8+(q%x-panx)*z; v=46+(q%y-pany)*z
                 call wire(x+z/2,y+z/2,u+z/2,v+z/2,merge(lilac,gold,k==switch))
               end associate
            enddo
            endif
            call frame(x,y,w,h,merge(red,steelc,k==laser))
         endif
         if(marks(i)) then
            call frame(x,y,w,h,lemon)
            call box(x-1,y-1,3,3,orange); call box(x+w-2,y+h-2,3,3,orange)
         endif
       end associate
    enddo
    x=8+(gx-panx)*z; y=46+(gy-pany)*z
    if(drag==3) then
       u=8+(ax-panx)*z; v=46+(ay-pany)*z
       call frame(min(x,u),min(y,v),abs(x-u)+z,abs(y-v)+z,ice)
    else if(pointing.or.key_mode) then
       w=z; h=z; c=merge(red,ice,bad_drop.or.tool==eraser.or.drag==2)
       if(((tool>=1.and.tool<=16).or.tool==flag_part).and.drag==0) then
          ghost=brush(tool,gx,gy)
          if(.not.placeable(ghost)) c=red
          if(tool==laser) h=ghost%w*z
          if(tool==car) w=ghost%w*z
          call symbol(tool,x+z/2,y+z/2)
          do b=max(46,y-9),min(45+chh,y+h+8)
             do a=max(8,x-9),min(7+cw,x+w+8)
                pic(a,b)=mix(pic(a,b),c,72)
                if(a<x.or.a>=x+w.or.b<y.or.b>=y+h) pic(a,b)=mix(pic(a,b),deep,70)
             enddo
          enddo
       endif
       call frame(x,y,w,h,c)
       if(fx_mono.and.c==red.and.tool/=eraser.and.drag/=2)then
          call line(x,y,x+z-1,y+z-1,milk)
          call line(x+z-1,y,x,y+z-1,milk)
       endif
    endif
    call mask_edges
  end subroutine
  subroutine extra_tools
    if(extra_x<122)return
    call keycap(1604,sw-110,4,48,'FIT',teal,'FIT THE SHEET WITH WHOLE ZOOM STEPS')
    call keycap(1600,sw-58,4,50,'F2 UI',brown,'DISPLAY SETTINGS')
    if(extra_x>=300)call stamp(sw-263,8,num(cw/zoom)//' X '//num(chh/zoom)//' CELLS    '//num(zoom)//' PX',1,ink)
  end subroutine
  subroutine mask_edges
    pic(:7,:)=ink; pic(8+cw:,:)=ink
    pic(:,:45)=ink; pic(:,46+chh:)=ink
    call frame(7,45,cw+2,chh+2,steelc)
  end subroutine
  subroutine dial(field,x,y,w,text)
    integer field,x,y,w
    character(*) text
    call keycap(500+field*2,x,y,15,'-',blue)
    call center(x+w/2,y+4,text,1,milk)
    call keycap(501+field*2,x+w-15,y,15,'+',blue)
  end subroutine
  subroutine bench_screen
    integer i,k,c
    character(62) issue
    character(72) msg
    pic=ink
    call draw_canvas
    call box(0,0,sw,23,paper)
    call extra_tools
    call stamp(9,8,'DECK DESIGNER',1,ink)
    call box(95,4,2,15,sand)
    call stamp(105,8,short(board%info%name,15),1,brown)
    call keycap(1700,201,4,38,'MAP',teal,'M / FIND, BOOKMARK OR EXTEND YOUR BAY')
    call lamp(248,11,merge(orange,teal,dirty))
    call keycap(meta,259,4,45,'TITLE',brown,'EDIT TITLE, AUTHOR, DESCRIPTION, TAGS AND RATING')
    call keycap(keep,307,4,42,merge('SAVE*','SAVE ',dirty),teal,'SAVE IN CUSTOM DECKS')
    call keycap(copy_as,352,4,55,'SAVE AS',blue,'SAVE TO A NEW SLOT WITHOUT OVERWRITING')
    call keycap(send,410,4,51,'EXPORT',blue,'SHARE A BAY WITH ITS CURRENT VERIFICATION')
    call keycap(go_back,464,4,42,'BACK',rust)
    call keycap(earlier,8,26,39,'UNDO',merge(blue,slate,level_undo>0))
    call keycap(later,49,26,39,'REDO',merge(blue,slate,last_undo>level_undo))
    call keycap(cut_parts,93,26,30,'CUT',blue)
    call keycap(copy_parts,125,26,36,'COPY',blue)
    call keycap(paste_parts,163,26,40,'PASTE',blue,'PASTE AT THE LAST CANVAS CELL')
    call keycap(duplicate_parts,205,26,37,'DUPE',blue,'DUPLICATE THE SELECTION')
    call keycap(trash,244,26,28,'DEL',rust)
    call keycap(lines_on,277,26,39,'GRID',merge(teal,slate,grid_on))
    call keycap(togglemode,318,26,45,'LOGIC',gold,'P / WIRE CIRCUITS. L TO SHOW CLASSIC LINKS.')
    call keycap(handbook,368,26,24,'?',blue,'F1 / DESIGNER GUIDE')
    dock_x=extra_x
    call palette
    if(extra_y>=72) then
       call panel_box(398,224,109,66,blue,deep,ink)
       call stamp(405,232,'SERVICE PANEL',1,mint)
       call stamp(405,246,'F2  DISPLAY',1,milk)
       call stamp(405,260,'P   LOGIC',1,milk)
       call stamp(405,274,'F5  PLAY',1,milk)
    endif
    dock_x=0; dock_y=extra_y
    call panel_box(5,218,390,46,blue,deep,ink)
    call keycap(farther,10,222,18,'-',slate)
    call stamp(34,226,num(zoom/12)//'X',1,frost)
    call keycap(closer,51,222,18,'+',slate)
    call keycap(scroll_left,73,222,15,'<',blue)
    call keycap(scroll_right,90,222,15,'>',blue)
    call keycap(scroll_up,107,222,23,'UP',blue)
    call keycap(scroll_down,132,222,23,'DN',blue)
    if(board%wiring%wide)then
       call keycap(1700,165,222,104,'WORLD MAP',teal,'SET A FENCE, CHANGE FALL LIMITS OR FIND YOUR START')
    else
       call dial(6,165,222,104,'WIDTH '//two(board%width))
    endif
    call dial(5,277,222,107,'WALL '//two(board%style))
    i=findloc(marks,.true.,dim=1)
    if(i==0) then
       call stamp(13,247,'SELECT A PART TO CHANGE IT   /   ERASE REMOVES IT',1,frost)
    else
       associate(p=>board%obj(i))
         k=p%k
         call stamp(13,247,part(k),1,peach)
         select case(k)
         case(car)
            call dial(1,80,242,62,'W '//num(p%w))
            call dial(2,146,242,69,arrows(p%d))
            call dial(3,219,242,72,'GO '//num(p%travel))
            call dial(4,294,242,91,num(p%duration)//' TICKS')
         case(laser)
            call dial(1,97,242,115,'HEIGHT '//num(p%w))
            call stamp(230,247,'LINKED TO ALL RELAYS',1,lilac)
         case(1:5)
            call dial(1,100,242,103,'LENGTH')
            call dial(7,212,242,116,part(k))
         case default
            call stamp(110,247,'ID '//num(p%serial)//'   X '//num(p%x)//'   Y '//num(p%y),1,ice)
         end select
       end associate
    endif
    if(board%wiring%bench) then
       dock_x=extra_x
       call keycap(run_test,399,220,106,'> RUN   F5',mint,'RUN THE WORKBENCH',23)
       call keycap(togglemode,399,246,106,'LOGIC PANEL',gold)
       dock_x=0
       call stamp(9,272,'WORKBENCH   P LOGIC    UNIT 06 OPTIONAL',1,ice)
       return
    endif
    dock_x=extra_x
    call keycap(run_test,399,220,106,'> PLAY   F5',mint,'PLAY FROM START TO VERIFY A SOLUTION',23)
    call keycap(run_here,399,246,57,'TEST AT',blue,'SHIFT F5 / PREVIEW FROM THE CURSOR. NO VERIFICATION.',17)
    call keycap(solve_now,458,246,47,'SOLVE',gold,'FIND OR WATCH A COMPUTER SOLUTION',17)
    issue=editor_issue; msg=issue; c=peach
    if(issue=='') then
       c=mint; msg=trim(status_of(sheet,editor_issue))//' / '//num(board%n)//' PARTS'
    endif
    if(allocated(sheet%computer%keys).and..not.allocated(sheet%solution%keys)) &
         msg=trim(status_of(sheet,editor_issue))//' / COMPUTER'
    if(recheck_delay>0) msg='RECHECKING THE LAST TAPE...'
    if(failure_tick/=0.and.recheck_delay==0) &
         msg=trim(status_of(sheet,editor_issue))//' / FAILED '//num(failure_tick)//' / SOLVE TO INSPECT'
    if(tutorial==1) msg='1/4  DRAG STEEL ACROSS THE YELLOW GAP'
    if(tutorial==2) msg='2/4  PICK THE GOLD CARD AND PLACE IT IN THE YELLOW BOX'
    if(fx_mono.and.tutorial==1)msg='1/4  DRAG STEEL ACROSS THE OUTLINED GAP'
    if(fx_mono.and.tutorial==2)msg='2/4  PLACE THE CARD IN THE OUTLINED SQUARE'
    if(tutorial==3) msg='3/4  PRESS PLAY AND WALK RIGHT TO THE EXIT'
    if(tutorial==4) msg='4/4  VERIFIED! GIVE IT A TITLE AND PRESS SAVE'
    if(tutorial==4.and..not.dirty) msg='4/4  SAVED! FIND YOUR BAY IN CUSTOM DECKS'
    if(tooltip/='') msg=tooltip
    if(issue/=''.and.tutorial==0.and.tooltip=='') msg='INVALID / '//issue
    dock_x=0
    call lamp(12,276,c)
    call stamp(23,273,short(msg,53+min(12,extra_x/6)),1,milk)
    dock_x=extra_x
    call stamp(350,273,num(gx)//' / '//num(gy),1,sky)
    call keycap(view_run,466,268,39,'WATCH',slate,'WATCH THE VERIFIED CREATOR RECORDING')
  end subroutine
  subroutine home_screen
    integer i
    call nameplate('DECK DESIGNER')
    call stamp(23,54,'WORK ORDERS',1,peach)
    call keycap(new_bay,21,69,198,'CREATE NEW BAY',orange,'START EMPTY OR COPY A TEMPLATE',21)
    call keycap(open_list,21,93,198,'EDIT EXISTING BAY',blue,'OPEN A BAY FROM CUSTOM DECKS',21)
    call keycap(new_book,21,117,198,'CREATE CAMPAIGN',teal,'ASSEMBLE SAVED BAYS INTO A DECK',21)
    call keycap(manage,21,141,198,'MANAGE CAMPAIGNS',blue,'CHANGE THE RUNNING ORDER OR PLAY A DECK',21)
    call keycap(bring,21,169,96,'IMPORT',blue,'OPEN A BAY, DECK OR RUN',20)
    call keycap(send,123,169,96,'EXPORT',blue,'SHARE A SAVED CREATION',20)
    call keycap(handbook,21,194,198,'DESIGNER GUIDE',slate,'FOUR PAGES OF SHORTCUTS AND TIPS',20)
    call panel_box(235,54,255,162,frost,slate,ink)
    call box(240,59,245,90,ink)
    do i=0,1
       call reel(282+76*i,102,33,clock60,1-2*i,paper,steelc,deep)
    enddo
    call leds(252,137,20,clock60,orange)
    call bot(436,142,3,-1,0,clock60,mint)
    call stamp(248,159,'FIRST DAY IN ENGINEERING?',1,milk)
    call stamp(248,173,'BUILD A BAY WITH UNIT 06.',1,frost)
    call keycap(lesson,247,187,229,'> START GUIDED BUILD',mint,'LEARN BY BUILDING A PLAYABLE BAY',21)
    if(recovery) then
       call keycap(recover_work,21,222,266,'RESTORE INTERRUPTED WORK',gold,hgt=22)
       call keycap(discard_recovery,295,222,195,'DISCARD RECOVERY',rust,hgt=22)
    else
       call keycap(lab_menu,21,222,198,'WORKBENCH',gold,'EXPERIMENT WITH CIRCUITS AND LIVE SIGNALS',22)
       call keycap(works,235,222,255,'LOGIC WORKS   /   8 BAYS',teal,'PLAY THE LOGIC CAMPAIGN',22)
    endif
    call footer('TAB TO MOVE   ENTER TO CHOOSE   ESC TO GO BACK')
  end subroutine
  subroutine footer(t)
    character(*) t
    call box(20,249,472,1,blue)
    if(pad_hints().and.view==details)then
       call stamp(22,260,cap(ctx_nav,5,8)//' TYPE    '//cap(ctx_nav,11,8)//' APPLY    '//cap(ctx_nav,6,8)//' CANCEL',1,ice)
    else if(pad_hints().and.(tooltip==''.or.index(tooltip,'ESC')>0))then
       call stamp(22,260,cap(ctx_nav,5,8)//' SELECT    '//cap(ctx_nav,6,8)//' BACK     LT RT CYCLE',1,mint)
    else if(tooltip=='') then
       call stamp(22,260,t,1,frost)
    else
       call stamp(22,260,tooltip,1,ice)
    endif
  end subroutine
  subroutine templates_screen
    integer i,x,y
    call nameplate('CREATE NEW BAY')
    call keycap(200,20,53,151,'EMPTY BAY',orange,hgt=24)
    call keycap(lesson,176,53,153,'GUIDED BUILD',mint,hgt=24)
    call keycap(1801,334,53,76,'NIGHT SHIFT',teal,'EIGHT FLOORS WITH SWITCHES, TAPES AND CHECKPOINTS',24)
    call keycap(1802,414,53,78,'ASCENT',teal,'CLIMB SEVENTY TWO ROWS WITH CHECKPOINTS',24)
    call stamp(21,89,'COPY A CAMPAIGN BAY / THE ORIGINAL STAYS SAFE',1,peach)
    do i=1,12
       x=20+mod(i-1,3)*159; y=104+(i-1)/3*22
       call loadrm(i)
       call keycap(200+i,x,y,153,two(i)//' '//trim(label),blue,hgt=20)
    enddo
    call stamp(21,200,'DESIGNER EXAMPLES',1,peach)
    call keycap(213,20,215,153,'NIGHT MAIL',teal,hgt=23)
    call keycap(214,179,215,153,'PARK AND RIDE',teal,hgt=23)
    call keycap(215,338,215,153,'FERRY SERVICE',teal,hgt=23)
    call footer('PICK ONE TO EDIT A NEW COPY')
  end subroutine
  subroutine list_rows(n,w)
    integer i,j,n,w,y,base
    character(5) prefix
    base=max(0,min(matches-n,pick-(n+1)/2))
    do i=1,min(n,matches)
       j=order(base+i); y=74+17*(i-1)
       prefix=merge('DECK ','BAY  ',directory(j)%deck)
       call keycap(299+base+i,18,y,w,prefix//short(directory(j)%name,w/6-7),merge(orange,slate,pick==base+i))
    enddo
    if(matches==0) then
       call stamp(27,98,'NO MATCHES',1,peach)
       call stamp(27,117,'CREATE A BAY OR',1,milk)
       call stamp(27,131,'IMPORT A FILE.',1,milk)
    endif
    call stamp(23,74+n*17+4,'ITEM '//two(merge(pick,0,matches>0))//' / '//two(matches),1,frost)
    if(matches>n) then
       call keycap(299+max(1,pick-1),18+w-62,74+n*17,28,'UP',blue)
       call keycap(299+min(matches,pick+1),18+w-32,74+n*17,30,'DN',blue)
    endif
  end subroutine
  subroutine library_screen
    integer i,k
    character(7),parameter :: filt(0:2)=[character(7)::'ALL','BAYS','DECKS']
    character(120) note
    character(52) summary
    type(caption) meta_info
    call nameplate('CUSTOM DECKS')
    call keycap(by_status,264,15,145,badges(verify_filter),brown,'FILTER BY VERIFICATION STATE',19)
    call keycap(filter_list,18,48,72,filt(filter),blue,'FILTER BY BAY OR CAMPAIGN',20)
    call keycap(sort_list,94,48,83,merge('BY NAME','BY SLOT',alphabetical),blue,'CHANGE THE SORT ORDER',20)
    call keycap(bring,181,48,67,'IMPORT',teal,'OR DROP A FILE HERE',20)
    call list_rows(5,230)
    if(load_ok) then
       look=max(1,min(reader%n,look))
       call keycap(read_info,18,199,117,'FULL DETAILS',blue,'READ ALL TEXT WITH SYSTEM FONTS')
       if(allocated(reader%bays(look)%computer%keys)) call keycap(watch_solver,138,199,110,'COMPUTER RUN',teal)
    endif
    call keycap(edit_it,18,217,48,'EDIT',blue)
    call keycap(open_copy,69,217,72,'EDIT COPY',blue)
    call keycap(rename_file,144,217,54,'RENAME',blue)
    call keycap(delete_it,201,217,47,'DELETE',rust)
    call keycap(clone_it,18,235,83,'DUPLICATE',blue)
    call keycap(send,104,235,65,'EXPORT',teal,'EXPORT A BAY OR THE ENTIRE DECK')
    call keycap(send_run,172,235,76,'EXPORT RUN',teal,'SEND YOUR LAST RUN OR THE CREATOR SOLUTION')
    if(load_ok) then
       associate(p=>reader%bays(look))
         meta_info=p%plan%info
         if(reader%collection) meta_info=reader%info
         call stamp(261,49,short(meta_info%name,30),1,milk)
         call stamp(457,49,'LV '//num(meta_info%rating),1,gold)
         call stamp(261,61,'BY '//short(meta_info%author,18),1,frost)
         if(meta_info%author=='') call stamp(280,61,'ANONYMOUS',1,frost)
         call stamp(395,61,short(meta_info%tags,16),1,peach)
         call preview(p%plan,262,74,228,92,.false.)
         note=shown(screen_hint(meta_info%note))
         do i=0,2
            call stamp(261,171+10*i,note(i*40+1:i*40+40),1,paper)
         enddo
         if(inside(260,48,230,150)) call region(read_info,260,48,230,150)
         summary=status_of(p)
         if(p%best>0) summary=trim(summary)//'  '//watch(p%best)
         if(reader%collection) then
            k=deck_status(reader)
            if(k<=2) call stamp(20,184,'DECK HAS '//trim(badges(k))//' BAYS',1,peach)
         endif
         call stamp(262,204,summary,1,mint)
         if(p%found==1) call valve(480,206)
         if(reader%collection) then
            call keycap(prev_bay,261,216,20,'<',blue)
            call center(376,220,two(look)//'/'//two(reader%n)//' '//short(p%plan%info%name,22),1,peach)
            call keycap(next_bay,470,216,20,'>',blue)
         endif
         call keycap(play_now,261,235,84,merge('RESUME '//two(reader%resume),'PLAY     ',reader%resume>1),mint)
         if(.not.p%plan%wiring%bench) call keycap(view_run,349,235,72,'SOLUTION',blue)
         if(.not.p%plan%wiring%bench) call keycap(view_mine,425,235,65,'MY RUN',blue)
       end associate
    else
       call bot(375,154,3,1,0,clock60,mint)
       call center(373,177,'DROP A BAY, DECK OR RUN',1,milk)
       call keycap(lesson,285,193,175,'GUIDED BUILD',orange,hgt=22)
    endif
    if(pad_hints())then
       call stamp(20,262,'LB RB BROWSE   '//cue(ctx_nav,10)//' PLAY   '//cue(ctx_nav,11)//' EDIT   TRIGGERS CYCLE',1,mint)
       return
    endif
    call stamp(20,262,'UP / DOWN BROWSE    ENTER PLAY    LEFT / RIGHT PREVIEW',1,frost)
    call keycap(lab_menu,379,257,111,'WORKBENCH',gold)
  end subroutine
  subroutine book_screen
    integer i
    call nameplate('CAMPAIGN DESK')
    call stamp(20,52,'SAVED BAYS',1,frost)
    call keycap(add_bay,131,47,92,'ADD BAY >',teal,hgt=20)
    call list_rows(5,205)
    call stamp(240,53,short(job%info%name,27),1,milk)
    call keycap(meta,423,47,66,'DETAILS',blue,hgt=20)
    do i=1,job%n
       call keycap(400+i,240,72+14*(i-1),249,two(i)//'  '//short(job%bays(i)%plan%info%name,28),&
            merge(orange,slate,i==book_row),hgt=13)
    enddo
    if(job%n>0) call stamp(23,183,status_of(job%bays(book_row)),1,peach)
    if(job%n==0) call stamp(254,104,'ADD A BAY FROM THE LEFT',1,peach)
    if(job%n>0) then
       call preview(job%bays(book_row)%plan,19,199,100,45,.false.)
       call keycap(move_up,124,199,47,'UP',blue)
       call keycap(move_down,175,199,47,'DOWN',blue)
       call keycap(remove_bay,124,222,98,'REMOVE BAY',rust)
    endif
    call keycap(keep,18,255,65,merge('SAVE*','SAVE ',dirty),teal)
    call keycap(copy_as,87,255,77,'SAVE AS',blue)
    call keycap(send,169,255,68,'EXPORT',blue)
    call keycap(play_now,245,255,244,'> PREVIEW FROM BAY '//two(book_row),mint)
  end subroutine
  subroutine form_screen
    integer i,y
    character(12),parameter :: captions(4)=[character(12)::'TITLE','CREATOR','DESCRIPTION','TAGS']
    character(120) t
    call nameplate('CARD DETAILS')
    do i=1,4
       y=51+(i-1)*29
       if(i==4) y=y+13
       select case(i)
       case(1)
          t=shown(form%name)
       case(2)
          t=shown(form%author)
       case(3)
          t=shown(form%note)
       case(4)
          t=shown(form%tags)
       end select
       call stamp(21,y+7,captions(i),1,peach)
       call region(600+i,102,y,385,merge(35,22,i==3))
       call soft(102,y,385,merge(35,22,i==3),ink)
       if(edit_field==i) then
          call frame(102,y,385,merge(35,22,i==3),mint)
          if(fresh_text) call box(108,y+4,368,merge(25,13,i==3),teal)
          if(.not.fresh_text.and.mod(clock60/25,2)==0) call box(109+6*mod(len_trim(t),60),&
                y+5+12*(len_trim(t)/60),2,10,mint)
       endif
       call stamp(109,y+7,t(:60),1,milk)
       if(i==3) call stamp(109,y+19,t(61:),1,milk)
    enddo
    call stamp(21,187,'DIFFICULTY',1,peach)
    do i=1,5
       call keycap(610+i,102+39*(i-1),181,34,num(i),merge(orange,blue,form%rating==i),hgt=19)
    enddo
    call keycap(read_info,21,214,175,'PREVIEW / SYSTEM TEXT',blue,hgt=22)
    call keycap(cancel,300,214,83,'CANCEL',blue,hgt=22)
    call keycap(apply,389,214,98,'APPLY',mint,hgt=22)
    call footer('TAB NEXT FIELD    TYPE TO REPLACE    RIGHT TO APPEND    ENTER APPLY')
  end subroutine
  subroutine help_screen
    integer i
    character(70) line_text
    character(70),parameter :: notes(9,4)=reshape([character(70)::&
      '01  BUILD YOUR FIRST BAY','CHOOSE EMPTY BAY OR A TEMPLATE. PICK STEEL AND DRAG A FLOOR.',&
      'PUT UNIT 06 ONE CELL ABOVE IT. ADD A CARD AND AN OUT DOOR.',&
      'TUBE OPTIONAL. F5 PLAYS OR RETURNS. HOLD R 0.75 S TO RESET.',&
      'SHIFT F5 TESTS FROM THE POINTER. ONLY REAL STARTS CAN VERIFY.',&
      'A RED GHOST MEANS BLOCKED. RIGHT DRAG ERASES. I PICKS A PART.',&
      'SELECT OR V MOVES. DRAG A BOX. SHIFT CLICK TO ADD OR REMOVE.',&
      'DOUBLE CLICK STEEL IN SELECT TO GRAB A WHOLE PLATFORM.',&
      'ARROWS AIM. SPACE PLACES. SHIFT ARROWS MOVE THE SELECTION.',&
      '02  RUN THE DESK','USE CTRL OR COMMAND WITH Z, SHIFT Z, X, C, V, D FOR EDITS.',&
      'CTRL OR COMMAND S SAVES. ADD SHIFT TO SAVE A NEW COPY.',&
      'G TOGGLES GRID. L REVEALS LINKS. E ERASES. [ ] CYCLE PARTS.',&
      'SCROLL TO ZOOM. MIDDLE DRAG PANS. USE THE ARROWS UNDER THE BAY.',&
      'SELECT A SHUTTLE. W IS WIDTH. GO IS DISTANCE. TICKS SET TIME.',&
      'ONE SECOND IS 60 TICKS. BLUE DOTS SHOW THE SHUTTLE PATH.',&
      'PARK ONE CORE PER SOCKET. TOUCH ALL RELAYS TO CUT THE BEAMS.',&
      'A LAMP OR REEL ON THE BACK WALL NEVER BLOCKS UNIT 06.',&
      '03  PUNCH A DECK','TITLE OPENS THE DETAILS CARD. YOU CAN LEAVE CREATOR BLANK.',&
      'SAVE DRAFTS ANY TIME. FINISH FROM START TO RECORD A SOLUTION.',&
      'THE DESK REPLAYS YOUR INPUTS BEFORE MARKING A BAY VERIFIED.',&
      'EXPORT A BAY OR BUILD A CAMPAIGN FROM SAVED COPIES OF BAYS.',&
      'ADD THE BAYS IN ORDER. SELECT A ROW TO REORDER OR PREVIEW.',&
      'CUSTOM DECKS KEEPS YOUR LAST RUN AND BEST TIME SEPARATE.',&
      'EXPORT RUN TO SHARE IT. DROP FILES ON THE LIBRARY TO IMPORT.',&
      'H WATCHES A SOLUTION. SPACE PAUSES IT. ARROWS CHANGE SPEED.',&
      '04  EXTENDED ADDRESS SPACE','BUILD LEFT, RIGHT, UP OR DOWN. AN OLD BAY? MAP THEN EXPAND.',&
      'F FITS ALL. SHIFT F FITS A SELECTION. HOME RETURNS TO ZERO.',&
      'SHIFT HOME FINDS UNIT 06. F9 OPENS MAP EVEN WHILE RUNNING.',&
      'TRY GO TO AND TYPE -1000,8. CLICK A DOT TO TRAVEL BACK.',&
      'BOOKMARK A SELECTION. NAME A CHIP. FIND BY NAME, TYPE OR ID.',&
      'FOLLOW A WIRE WITH SOURCE OR OUTPUT. GOLD SENDS. BLUE RECEIVES.',&
      'FLAG ABOVE STEEL OR TAPE SAVES A CHECKPOINT WHEN YOU LAND.',&
      'FENCE SETS PLAY EDGES. FALL LIMIT STOPS LONG DROPS.'],[9,4])
    call nameplate('DESIGNER GUIDE')
    do i=1,9
       line_text=notes(i,guide_page)
       if(fx_mono)then
          if(guide_page==1.and.i==6)line_text='AN X MEANS BLOCKED. RIGHT DRAG ERASES. I PICKS A PART.'
          if(guide_page==2.and.i==7)line_text='ONE SECOND IS 60 TICKS. DOTS SHOW THE SHUTTLE PATH.'
          if(guide_page==4.and.i==7)line_text='ENGINEERING PINS / SOLID SENDS. HOLLOW RECEIVES.'
       endif
       call stamp(27,44+i*19,line_text,1,merge(peach,milk,i==1))
    enddo
    call keycap(prev_guide,25,240,106,'< PREVIOUS',blue,hgt=21)
    call center(255,247,two(guide_page)//' / 04',1,mint)
    call keycap(next_guide,380,240,106,'NEXT >',blue,hgt=21)
  end subroutine
  subroutine result_screen
    character(43) msg
    integer i
    call panel_box(78,47,356,194,milk,paper,sand)
    call box(84,53,344,34,teal)
    msg='BAY ONLINE'
    if(testing) msg='TEST COMPLETE'
    if(view==custom_end) then
       msg='DECK COMPLETE'
       if(skipped.or.any(job%bays(:job%n)%best==0)) msg='END OF DECK'
       if(testing) msg='END OF PREVIEW'
    endif
    call center(256,63,msg,2,milk)
    call bot(125,175,2,1,4,clock60,mint)
    if(view==custom_end) then
       call stamp(167,106,short(job%info%name,36),1,ink)
       call stamp(167,128,num(count(job%bays(:job%n)%best>0))//' / '//num(job%n)//' BAYS ONLINE',1,brown)
       if(.not.testing) then
          i=sum(job%bays(:job%n)%found)
          call stamp(167,147,num(i)//' TUBES   BESTS '//watch(sum(job%bays(:job%n)%best)),1,ink)
       endif
       call keycap(go_back,111,197,290,'RETURN',teal,hgt=23)
    else
       msg='RETURN TO LIBRARY'
       if(testing) msg='RETURN TO EDITING'
       if(job%collection) msg=merge('NEXT BAY     ','FINISH DECK  ',which<job%n)
       call stamp(163,102,short(sheet%plan%info%name,40),1,ink)
       call stamp(163,120,'TIME '//watch(elapsed),1,brown)
       if(has_prize) call stamp(286,120,merge('TUBE SECURED','TUBE MISSED ',tube==1),1,rust)
       if(testing) then
          if(from_here.or.play_return==binder) then
             call stamp(163,141,'PREVIEW / NO VERIFICATION',1,rust)
          else
             call stamp(163,141,status_of(sheet),1,teal)
             call stamp(163,159,'SAVE YOUR RECORDING IN THE EDITOR',1,ink)
          endif
       else
          call stamp(163,142,'BEST '//watch(sheet%best),1,teal)
          if(personal_best) call stamp(285,142,'NEW BEST',1,rust)
       endif
       call keycap(continue_run,94,195,178,msg,teal,hgt=24)
       call keycap(retry,277,195,68,'RETRY',blue,hgt=24)
       call keycap(go_back,350,195,68,'BACK',rust,hgt=24)
    endif
  end subroutine
  subroutine search_screen
    character(55) state
    integer i,w,clr
    character(19),parameter :: goals(3)=[character(19)::'ANY COMPLETION','INCLUDE TUBE','BEAT BEST TIME']
    character(10),parameter :: budgets(3)=[character(10)::'QUICK','STANDARD','EXTENDED']
    call nameplate('ROUTE SOLVER')
    do i=1,3
       call keycap(900+i,20+159*(i-1),48,154,goals(i),merge(orange,blue,solver_goal==i),hgt=20)
       call keycap(910+i,20+159*(i-1),71,154,budgets(i),merge(teal,slate,solver_budget==i),hgt=17)
    enddo
    call panel_box(20,94,473,99,steelc,ink,deep)
    state='READY / CHOOSE A GOAL AND START'; clr=mint
    select case(search_status)
    case(busy)
       state='SEARCHING / '//objective; clr=sky
    case(solved)
       state='SOLUTION FOUND'
       if(sheet%computer%prize==1) state='SOLUTION FOUND WITH TUBE'
    case(cancelled)
       state='SEARCH CANCELLED'; clr=peach
    case(limited)
       state='NO SOLUTION FOUND WITHIN SEARCH LIMITS'; clr=peach
    case(invalid)
       state='INVALID / '//fault(sheet%plan); clr=red
    end select
    call lamp(34,109,clr)
    call stamp(47,106,state,1,clr)
    call stamp(32,124,'STATES '//num(examined),1,paper)
    if(search_ms==0.and.examined>0) then
       call stamp(179,124,'<1 MS',1,paper)
    else
       call stamp(179,124,num(search_ms)//' MS',1,paper)
    endif
    call stamp(295,124,'OBJECTIVES '//num(best_tasks)//' / '//num(total_tasks),1,ice)
    call leds(428,122,8,clock60,mint)
    call box(32,138,446,4,blue)
    call box(32,138,446*best_tasks/max(1,total_tasks),4,clr)
    call stamp(32,151,'COMPUTER SOLUTION',1,gold)
    if(allocated(sheet%computer%keys)) call stamp(153,151,watch(len(sheet%computer%keys)),1,milk)
    call stamp(258,151,'CREATOR',1,mint)
    if(.not.allocated(sheet%solution%keys)) call stamp(325,151,'NO RUN',1,frost)
    if(allocated(sheet%solution%keys)) call stamp(325,151,watch(len(sheet%solution%keys)),1,milk)
    if(failure_tick>0) then
       call stamp(32,172,'FAILED RUN / CHECK TICK '//num(failure_tick),1,peach)
       call keycap(inspect_run,295,167,182,'INSPECT FAILED RUN',rust)
    else
       call stamp(32,172,'A SEARCH LIMIT CANNOT PROVE A BAY IMPOSSIBLE.',1,frost)
    endif
    if(search_status==busy) then
       call keycap(cancel_solver,20,203,471,'STOP SEARCH    ESC',orange,hgt=30)
    else
       call keycap(start_solver,20,203,147,'> START SEARCH',mint,hgt=27)
       call keycap(watch_solver,172,203,163,'WATCH COMPUTER',merge(blue,slate,allocated(sheet%computer%keys)),hgt=27)
       call keycap(save_cpu,340,203,152,'EXPORT COMPUTER RUN',blue,hgt=27)
    endif
    call footer('SAVE IN THE EDITOR TO KEEP THE COMPUTER TAPE. NO PLAYER CREDIT.')
  end subroutine
  subroutine export_notice
    nports=0
    call panel_box(35,83,442,120,frost,deep,ink)
    call center(256,102,'NO CONFIRMED SOLUTION',2,peach)
    call center(256,130,'OTHER OPERATORS MAY BE UNABLE TO FINISH. EXPORT ANYWAY?',1,milk)
    call keycap(proceed_export,47,157,119,'EXPORT ANYWAY',orange,hgt=26)
    call keycap(check_instead,171,157,105,'RUN SOLVER',blue,hgt=26)
    call keycap(test_instead,281,157,89,'PLAYTEST',teal,hgt=26)
    call keycap(cancel,375,157,88,'CANCEL',blue,hgt=26)
  end subroutine
  subroutine messages
    if(question/=0) then
       nports=0
       call panel_box(61,92,390,103,milk,deep,ink)
       call center(256,117,prompt,1,milk)
       call keycap(cancel,87,150,155,'CANCEL',teal,hgt=24)
       call keycap(apply,271,150,155,'CONFIRM',rust,hgt=24)
    else if(export_alert) then
       call export_notice
    else if(toast_ticks>0.and..not.(atlas_open.and.view==workbench)) then
       call soft(21,265,470,20,ink)
       call center(256,271,screen_hint(toast),1,gold)
    endif
  end subroutine
end module
