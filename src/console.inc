! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
  subroutine open_panel()
    if(preview_mode.or.drag/=0)return
    input_requested=.false.;panel_page=1;row_no=1;station_note='';armed=0;clash=0;capture=.false.
    call release_all;call buzz(0,0)
  end subroutine
  subroutine restore_binding(i,j,l)
    integer i,j,l,m,k,h
    do m=l,l+1
       k=defaults(m,i)
       if(k/=0)then
          do h=first_act(j),first_act(j+1)-1
             where(binding(l:l+1,h)==k)binding(l:l+1,h)=0
          enddo
       endif
       binding(m,i)=k
    enddo
    profile_dirty=.true.
  end subroutine
  subroutine bind_seat_event(k,pad)
    integer k,i,l,m
    logical pad
    if(.not.listen.and.pad)return
    if((pad.and.k==5).or.(.not.pad.and.k==41))then
       capture=.false.;station_note='CANCELLED';return
    endif
    if((slot_no>2).neqv.pad)then
       if(.not.pad.and.k==40)capture=.false.
       if(pad.and.k==2)capture=.false.
       return
    endif
    if(k==61.or.k==69.or.k==0)return
    m=first_act(group_id)+row_no-1;l=merge(3,1,pad)
    clash=0;replace_key=k;capture=.false.;profile_dirty=.true.
    do i=first_act(group_id),first_act(group_id+1)-1
       if(.not.any(binding(l:l+1,i)==k))cycle
       if(i/=m)then
          clash=i;return
       endif
       where(binding(l:l+1,i)==k)binding(l:l+1,i)=0
    enddo
    binding(slot_no,m)=k;station_note='BINDING STORED'
  end subroutine
  subroutine panel_key(key,pad)
    integer key,k,i,j,n,d,r,l,m,v(knob_count)
    logical pad
    k=key
    if(capture)then
       call bind_seat_event(key,pad);return
    endif
    if(pad)k=fixed_key(key)
    station_note='';m=first_act(group_id)+row_no-1;l=merge(3,1,slot_no>2)
    if(clash>0)then
       if(k/=40.and.k/=41)return
       if(k==40)then
          where(binding(l:l+1,clash)==replace_key)binding(l:l+1,clash)=0
          binding(slot_no,m)=replace_key;profile_dirty=.true.
       endif
       clash=0;return
    endif
    if(armed/=0.and.k/=armed)armed=0
    if(k==41.or.k==61)then
       panel_page=0;call store_input;call buzz(0,0);return
    endif
    if(k==75.or.k==78.or.k==43)then
       panel_page=1+modulo(panel_page-1+merge(-1,1,k==75),3)
       row_no=1;return
    endif
    if(k==58.or.k==76)then
       if(armed==0)then
          armed=k;return
       endif
       if(armed==58)then
          binding=defaults;tuning=standard
       else if(panel_page==2)then
          binding(l:l+1,first_act(group_id):first_act(group_id+1)-1)=&
             defaults(l:l+1,first_act(group_id):first_act(group_id+1)-1)
       else
          tuning=standard
       endif
       profile_dirty=.true.;armed=0;station_note='DEFAULTS RESTORED';return
    endif
    n=knob_count
    if(panel_page==2)n=first_act(group_id+1)-first_act(group_id)
    if(k==82.or.k==81)row_no=1+modulo(row_no-1+merge(-1,1,k==82),n)
    d=merge(-1,1,k==80)
    select case(panel_page)
    case(1)
       v=tuning
       if(k==42)v(row_no)=standard(row_no)
       if(k==79.or.k==80.or.k==40)then
          i=row_no;v(i)=v(i)+d
          if(dial_maximum(i)<=3)v(i)=modulo(v(i),dial_maximum(i)+1)
       endif
       if(valid_dials(v))then
          if(any(tuning/=v))profile_dirty=.true.
          tuning=v
          if(tuning(16)==0)call buzz(0,0)
       else
          station_note='PRESS MUST EXCEED RELEASE / CHECK RANGE'
       endif
    case(2)
       if(k==79.or.k==80)slot_no=1+modulo(slot_no-1+d,4)
       if(k==44.or.k==21)then
          group_id=1+modulo(group_id-1+merge(1,-1,k==44),7);row_no=1
       endif
       if(k==40)then
          capture=.true.;listen=.not.pad
       endif
       if(k==42.or.k==77)then
          binding(slot_no,m)=0;profile_dirty=.true.
       endif
       if(k==74.or.k==22)call restore_binding(m,group_id,l)
    case(3)
       if(current_pad>0.and.(k==79.or.k==80))then
          call select_unit(1+modulo(current_pad-1+d,size(units)))
       endif
       if(current_pad>0.and.k==40)then
          if(units(current_pad)%rumble.and.tuning(16)>0)then
             call buzz(80,240);station_note='SENDING SHORT PULSE'
          else
             station_note='RUMBLE DISABLED OR UNAVAILABLE'
          endif
       endif
    end select
  end subroutine
  subroutine panel_click(x,y,button)
    integer x,y,button,j,limit
    if(capture)then
       call bind_seat_event(511+min(5,button),.false.);return
    endif
    if(button==3.or.y>262)then
       call panel_key(esc,.false.);return
    endif
    if(clash>0)then
       call panel_key(enter,.false.);return
    endif
    if(y>=35.and.y<60)then
       panel_page=1+min(2,max(0,(x-14)/162));row_no=1
    else if(panel_page==3)then
       call panel_key(merge(right,enter,y<96),.false.)
    else if(y>=78.and.y<218)then
       limit=merge(knob_count,first_act(group_id+1)-first_act(group_id),panel_page==1)
       j=max(1,min(limit-6,row_no-3))+(y-78)/20
       row_no=min(j,limit)
       if(panel_page==1)then
          call panel_key(merge(left,right,x<355),.false.)
       else
          slot_no=max(1,min(4,1+(x-153)/85));call panel_key(enter,.false.)
       endif
    else if(panel_page==2)then
       call panel_key(space,.false.)
    endif
  end subroutine
  function option_value(j)result(t)
    integer j
    character(16) t
    character(14),parameter :: labels(0:3)=[character(14)::'AUTOMATIC','KEYBOARD','POSITIONS','PAD LABELS']
    t=num(tuning(j))
    if(j<=6.or.j==17)t=trim(t)//'%'
    if(j==12.or.j==13)t=trim(t)//' TICKS'
    if(dial_maximum(j)==1)t=merge('ON ','OFF',tuning(j)==1)
    if(j==18)t=labels(tuning(j))
  end function
  subroutine draw_panel()
    integer j,k,n,a,x,y,m,i,c,z
    character(16),parameter :: names(*)=[character(16)::'01   RESPONSE','02   BINDINGS','03   LIVE TEST']
    character(73) note
    call panel_box(5,3,502,282,steelc,deep,ink)
    call box(10,8,492,24,paper)
    call stamp(21,13,'OPERATOR INPUT',2,ink)
    call stamp(332,16,'PC-66   /   LOCAL PROFILE',1,brown)
    do j=1,3
       x=14+(j-1)*162
       call soft(x,36,159,21,merge(orange,slate,j==panel_page))
       call center(x+79,43,names(j),1,merge(ink,milk,j==panel_page))
    enddo
    if(panel_page==3)then
       call instruments
    else
       n=knob_count
       if(panel_page==2)n=first_act(group_id+1)-first_act(group_id)
       a=max(1,min(n-6,row_no-3))
       if(panel_page==1)then
          call stamp(23,65,'CALIBRATION AND ACCESSIBILITY',1,peach)
          call stamp(313,65,'<    ADJUST    >',1,ice)
       else
          call stamp(23,65,group_label(group_id),1,peach)
          call stamp(166,65,'KEY 1         KEY 2         PAD 1         PAD 2',1,ice)
       endif
       do j=a,a+6
          y=78+20*(j-a);c=merge(teal,slate,j==row_no)
          call box(16,y,476,18,c)
          if(j==row_no)call box(16,y,4,18,orange)
          if(panel_page==1)then
             call stamp(26,y+5,dial_label(j),1,milk)
             call box(158,y+7,126,5,ink)
             call box(158,y+7,126*tuning(j)/dial_maximum(j),5,merge(gold,mint,j==row_no))
             call center(365,y+5,trim(option_value(j)),1,milk)
             call stamp(457,y+5,'<  >',1,ice)
          else
             m=first_act(group_id)+j-1
             call stamp(26,y+5,act_name(m),1,milk)
             do i=1,4
                x=153+85*(i-1)
                k=merge(1,0,j==row_no.and.slot_no==i)
                if(k==1)call box(x,y,83,18,orange)
                call center(x+41,y+5,trim(short(key_name(binding(i,m),i>2),12)),1,merge(ink,milk,k==1))
             enddo
          endif
       enddo
       call box(495,78,2,138,blue)
       call box(494,78+125*(row_no-1)/(n-1),4,13,peach)
       if(panel_page==1)then
          call stamp(21,222,'LEFT / RIGHT ADJUST      WEST OR BACKSPACE RESTORES ONE SETTING',1,milk)
       else
          call stamp(21,222,'SOUTH SET   WEST CLEAR   NORTH GROUP   LS OR S RESTORE ROW   LT GROUP X2',1,milk)
       endif
    endif
    note=station_note
    if(note=='')note='HOLD VIEW + MENU 1.2 S FOR CLASSIC     MENU OR F1 TWICE RESETS INPUT'
    if(armed/=0)note='PRESS AGAIN TO RESTORE '//merge('ALL CONTROLS','THIS GROUP  ',armed==58)
    if(capture)note='PRESS A '//merge('PAD BUTTON OR AXIS','KEY OR MOUSE      ',slot_no>2)//'   /   VIEW OR ESC CANCELS'
    if(clash>0)note='USED BY '//trim(act_name(clash))//' / SOUTH OR ENTER TO MOVE IT   EAST CANCELS'
    call soft(15,235,482,23,ink);call center(256,243,trim(note),1,lemon)
    call stamp(21,268,'LB / RB OR PG UP / DN   PAGE',1,ice)
    call stamp(348,268,'EAST / ESC   SAVE + BACK',1,peach)
  end subroutine
  subroutine instruments
    integer x,y,i,j,k,r,u,v,c,pct,kind,nb,na
    character(64) info
    character(18),parameter :: types(0:10)=[character(18)::'UNKNOWN','STANDARD','XBOX 360','XBOX ONE',&
      'PS3','PS4','PS5','SWITCH PRO','JOY-CON LEFT','JOY-CON RIGHT','JOY-CON PAIR']
    if(current_pad==0)then
       call center(256,105,'NO GAMEPAD',2,peach)
       call center(256,136,'CONNECT BY USB OR PAIR IN BLUETOOTH SETTINGS.',1,milk)
       if(unmapped>0)call center(256,154,'JOYSTICK WITHOUT SDL MAPPING / CHECK GAMEPAD MODE.',1,ice)
       return
    endif
    associate(d=>units(current_pad))
      call stamp(20,64,'< '//num(current_pad)//' / '//num(size(units))//' >  '//&
           short(ascii_label(pad_GetGamepadName(d%ptr)),51),1,lemon)
      kind=pad_GetGamepadType(d%ptr);if(kind<0.or.kind>10)kind=0
      nb=0;na=0
      do j=1,26
         if(pad_GamepadHasButton(d%ptr,j-1))nb=nb+1
      enddo
      do j=1,6
         if(pad_GamepadHasAxis(d%ptr,j-1))na=na+1
      enddo
      info=trim(types(kind))//'  '//num(nb)//' BUTTONS  '//num(na)//' AXES   '//merge('RUMBLE','      ',d%rumble)
      i=pad_GetGamepadPowerInfo(d%ptr,pct)
      if(i>=2.and.pct>=0.and.pct<=100)info=trim(info)//'   BATTERY '//num(pct)//'%'
      call stamp(20,79,info,1,ice)
      do i=1,2
         x=79+(i-1)*124;y=139
         call disk(x,y,45,steelc);call disk(x,y,43,ink)
         call disk(x,y,43*tuning(i)/100,blue)
         call box(x-41,y,83,1,slate);call box(x,y-41,1,83,slate)
         u=d%axis(2*i-1)*39/32767;v=d%axis(2*i)*39/32767
         call disk(x+u,y+v,5,orange);call disk(x+u,y+v,2,milk)
         call center(x,191,num(d%axis(2*i-1)*100/32767)//' / '//num(d%axis(2*i)*100/32767),1,paper)
         x=266+111*(i-1)
         call stamp(x,99,merge('LT','RT',i==1),1,peach)
         call box(x+17,99,84,7,blue);call box(x+17,99,max(0,d%axis(4+i)*84/32767),7,gold)
         call box(x+17+84*tuning(5)/100,97,1,11,milk)
      enddo
      do i=1,16
         x=263+56*mod(i-1,4);y=117+21*((i-1)/4)
         call soft(x,y,53,18,merge(orange,blue,d%down(i)))
         call center(x+26,y+5,trim(key_name(i,.true.)),1,merge(ink,milk,d%down(i)))
      enddo
      call stamp(20,217,'LEFT / RIGHT SELECT DEVICE     SOUTH TEST RUMBLE     CENTRE DOT = REST',1,milk)
    end associate
  end subroutine
  subroutine paint_station()
    integer i,x,y,k,g,j,n,id,u,v,tag
    character(82) note
    character(12) name
    if(pad_recent.and.view==workbench.and..not.cursor_pad.and.&
         (context_id()==ctx_edit.or.context_id()==ctx_bench))call tile_cursor
    if(pad_recent.and.context_id()==ctx_nav.and..not.settings_open.and..not.typing_pad)then
       if(focus<1.or.focus>nports)call restore_port
       key_mode=.true.
    endif
    call paint
    g=context_id()
    if(pad_recent.and.g==ctx_nav.and..not.settings_open.and.nports>0.and.&
         (paper_open.or.view>=studio_home.and.view/=custom_end.or.question/=0))then
       if(focus<1.or.focus>nports)call restore_port
       associate(p=>ports(:,focus))
         call frame(p(2),p(3),p(4),p(5),lemon)
         if(tuning(15)==1)call frame(p(2)-1,p(3)-1,p(4)+2,p(5)+2,ink)
       end associate
    endif
    if(pad_recent.and.(g==ctx_edit.or.g==ctx_bench).and.cursor_pad)then
       call frame(mx-5,my-5,11,11,ink)
       call frame(mx-4,my-4,9,9,lemon)
       call box(mx-1,my-1,3,3,milk)
    endif
    if(pad_hints().and.view==workbench.and..not.settings_open.and..not.paper_open.and..not.atlas_open.and.&
       question==0.and..not.export_alert.and.toast_ticks==0)then
       g=merge(ctx_bench,ctx_edit,live)
       note=cue(g,5)//' USE  '//cue(g,7)//' TOOLS  '//cue(g,11)//' COMMANDS  '//cue(g,8)//' BAG  '//cue(g,16)//' PINS'
       if(.not.patching_mode)note=cue(g,5)//' PLACE  '//cue(g,7)//' TOOLS  '//cue(g,11)//' COMMANDS  '//&
            cue(g,15)//' MAP  '//cue(g,12)//' PLAY'
       if(panel_mode)note='D-PAD SELECT    TRIGGERS CYCLE    '//cue(ctx_nav,5)//' USE    '//cue(ctx_nav,6)//' CANVAS'
       if(panel_mode.and.tooltip/='')note=tooltip
       if(panel_mode.and.index(note,'CLICK')>0)note='D-PAD SELECT    SOUTH USE    EAST CANVAS'
       if(active_pin/=0.and..not.panel_mode)note=merge('OUTPUT ','INPUT  ',active_pin>0)//num(abs(active_pin))//&
            '   LB / RB PIN    '//cue(g,5)//' CONNECT OR INSPECT    '//cue(g,6)//' CANCEL'
       call box(6,sh-19,500,16,ink);call center(256,sh-15,trim(short(note,80)),1,mint)
    endif
    dock_x=(sw-512)/2;dock_y=(sh-288)/2
    if(show_commands)then
       n=merge(size(running_cmd),size(commands),live)
       call panel_box(56,15,400,256,steelc,deep,ink)
       call box(60,19,392,24,paper);call stamp(76,24,'COMMAND BANK',2,ink)
       do i=1,n
          x=68+126*mod(i-1,3);y=52+27*((i-1)/3)
          if(live)then
             name=live_names(i)
          else
             name=command_names(i)
          endif
          call soft(x,y,122,23,merge(orange,blue,i==command_no))
          call center(x+61,y+8,trim(name),1,merge(ink,milk,i==command_no))
       enddo
       call center(256,249,'SOUTH   SELECT      EAST   CANCEL',1,milk)
    endif
    if(typing_pad)call draw_type
    if(panel_page>0)call draw_panel
    if(disconnect_ticks>0)then
       call soft(26,4,460,20,ink)
       call center(256,10,'PAD DISCONNECTED / USE KEYBOARD OR CONNECT A CONTROLLER',1,peach)
    endif
    dock_x=0;dock_y=0
  end subroutine
