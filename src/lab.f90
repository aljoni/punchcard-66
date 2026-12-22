! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
module lab
  use workstation
  implicit none
contains
  include 'survey.inc'
  include 'hall_screen.inc'
  subroutine patch_catalogue
    integer i,x,y
    call nameplate('WORKBENCH')
    call stamp(22,49,'CHOOSE A MACHINE TO OPEN AND EDIT',1,mint)
    call keycap(1901,284,43,206,merge('SHOW LOGIC EXAMPLES','PAPER MACHINES   > ',paper_examples),gold,hgt=19)
    call keycap(1803,187,65,149,'COAST TO COAST',teal,'SWITCH AND COUNTER TWO MILLION CELLS APART',24)
    call keycap(1804,340,65,150,'CLOCK DISTRICT',teal,'NAVIGATE TWELVE BANKS OF BINARY COUNTERS',24)
    call keycap(1201,21,65,162,'+  NEW WORKBENCH',orange,'START EMPTY. SWITCH TO PARTS TO ADD UNIT 06.',24)
    do i=2,11
       x=21+237*mod(i,2); y=99+(i-2)/2*29
       if(paper_examples)then
          call keycap(1909+i,x,y,231,'',merge(teal,slate,mod(i,2)==0),press_tips(i-1),26)
          call stamp(x+26,y+9,press_names(i-1),1,milk)
       else
          call keycap(1200+i,x,y,231,'',merge(sea,slate,mod(i,2)==0),'OPEN AN EDITABLE EXAMPLE',26)
          call stamp(x+26,y+9,sample_names(i),1,milk)
       endif
       call lamp(x+12,y+12,lead_colour(1+mod(i,4)))
       call stamp(x+210,y+9,'>',1,mint)
    enddo
    if(paper_examples)then
       call footer('F5 RUN    B PAPER    CLICK A MACHINE TO SEE ITS HEAD')
    else
       call footer('CHOOSE AN EXAMPLE. RUN IT AND CLICK A SWITCH.')
    endif
  end subroutine
  subroutine campaign_list
    integer i,y
    call nameplate(trim(job%info%name))
    call stamp(22,49,'SELECT A BAY TO PLAY',1,mint)
    call stamp(302,49,'BEST     TUBE     TEMPLATE',1,frost)
    do i=1,8
       y=63+23*(i-1)
       call keycap(1300+i,21,y,370,'',merge(teal,slate,i==job%resume),screen_hint(job%bays(i)%plan%info%note),21)
       call stamp(30,y+7,two(i),1,gold)
       call stamp(58,y+7,job%bays(i)%plan%info%name,1,milk)
       if(job%bays(i)%best>0) call stamp(279,y+7,watch(job%bays(i)%best),1,mint)
       if(job%bays(i)%found==1) call valve(372,y+10)
       call keycap(1400+i,399,y,90,'EDIT COPY',blue,'OPEN A COPY IN DECK DESIGNER',21)
    enddo
    if(pad_hints())then
       call footer(cue(ctx_nav,5)//' SELECT   TRIGGERS CYCLE    '//cue(ctx_play,5)//' PAPER IN PLAY')
       return
    endif
    call footer('B PAPER   E SWITCH   L WIRING   Z REWIND   H SOLUTION')
  end subroutine
  subroutine parts_drawer
    integer i,x,y,k
    call panel_box(398,26,109,191,blue,slate,ink)
    do i=1,7
       call keycap(1150+i,402,28+14*(i-1),101,drawer(i),merge(teal,deep,i==group_no),hgt=14)
    enddo
    do i=1,12
       k=palette_ids(i,group_no); if(k==0) cycle
       x=403+mod(i-1,4)*25; y=128+(i-1)/4*23
       call keycap(merge(1100+k,1306+k,k<=44),x,y,24,'',merge(orange,ink,k==part_no),trim(device(k))//' / '//legend(k),23)
       call draw_chip(standard_chip(k,0,0),x+12,y+10,16,1,.true.)
    enddo
    k=max(1,part_no)
    do i=1,12
       if(inside(403+mod(i-1,4)*25,128+(i-1)/4*23,24,23).and.palette_ids(i,group_no)>0) k=palette_ids(i,group_no)
    enddo
    if(part_no>0.or.inside(403,128,100,69)) then
       call center(452,202,device(k),1,lemon)
    else
       call center(452,202,merge('WIRE  ','SELECT',part_no==-1),1,lemon)
    endif
  end subroutine
  subroutine favourites
    integer i,k,x,y
    integer,parameter :: fav(16)=[g_key,g_button,g_high,g_low,g_and,g_not,g_xor,g_joint,&
         g_clock,g_delay,g_d,g_count,g_lamp,g_rgb,g_digit,g_panel]
    if(extra_y<54)return
    call stamp(403,228,'QUICK PARTS',1,peach)
    do i=1,min(16,4*((extra_y-24)/24))
       k=fav(i); x=403+25*mod(i-1,4); y=241+24*((i-1)/4)
       call keycap(merge(1100+k,1306+k,k<=44),x,y,24,'',merge(orange,slate,k==part_no),trim(device(k))//' / '//legend(k),23)
       call draw_chip(standard_chip(k,0,0),x+12,y+10,16,1,.true.)
    enddo
  end subroutine
  subroutine live_console
    integer n,i,j,k,a,b,x,y,t
    character(8),parameter :: speeds(5)=[character(8)::'1 HZ','10 HZ','60 HZ','120 HZ','240 HZ']
    call panel_box(398,26,109,191,blue,deep,ink)
    call lamp(409,39,merge(gold,mint,halt))
    call stamp(421,36,merge('PAUSED ','RUNNING',halt),1,milk)
    call stamp(406,51,'TICK '//num(ticks),1,sky)
    call keycap(sim_hold,403,64,99,merge('> RESUME','II PAUSE',halt),merge(mint,orange,halt))
    call keycap(sim_step,403,82,48,'STEP',blue,'PERIOD / EXECUTE ONE TICK')
    call keycap(sim_back,454,82,48,'< BACK',blue,'Z / REWIND ONE TICK')
    call keycap(sim_rate,403,100,99,'RATE '//speeds(lab_speed),teal,'CLICK TO CHANGE SPEED')
    call keycap(sim_reset,403,118,99,'RESET',rust,'RESET NOW OR HOLD R FOR 0.75 SECONDS')
    call keycap(probe_key,403,136,99,'ANALYSER',merge(mint,blue,analysing),'CLICK A PIN TO ADD ITS TRACE')
    call keycap(clear_trace,403,154,99,'CLEAR TRACES',slate)
    call keycap(cycle_layer,403,172,99,layers(layer),blue,'L / CHANGE WIRING VIEW')
    call keycap(sim_edit,403,191,99,'EDIT',gold,hgt=21)
    dock_x=0; dock_y=extra_y
    if(extra_y>=130)then
       dock_x=extra_x; dock_y=0
       call panel_box(398,224,109,85,blue,deep,ink)
       call stamp(405,233,'PROBES',1,peach)
       call stamp(405,247,num(count(probes(:trace_rows)>0))//' OF '//num(trace_rows),1,ice)
       call stamp(405,263,'I    ANALYSER',1,milk)
       call stamp(405,275,'L    WIRING',1,milk)
       call stamp(405,287,'M    SOUND',1,milk)
       dock_x=0; dock_y=extra_y
    endif
    if(.not.analysing) return
    dock_y=extra_y-11*(trace_rows-4)
    call panel_box(6,218,499+extra_x,4+11*trace_rows,blue,ink,deep)
    do j=0,13+extra_x/32
       call box(76+32*j,220,1,11*trace_rows-1,slate)
    enddo
    do j=1,trace_rows
       if(probes(j)==0.or.probes(j)>rack%n*2*wiring_map%bank) cycle
       n=wiring_map%net(probes(j))
       y=222+(j-1)*11; x=492+extra_x
       k=(probes(j)-1)/(2*wiring_map%bank)+1
       call stamp(12,y,short(num(rack%c(k)%id)//merge('Q','I',mod(probes(j)-1,2*wiring_map%bank)>=wiring_map%bank)//&
            num(mod(probes(j)-1,wiring_map%bank)+1),7),1,lead_colour(mod(j-1,4)+1))
       call stamp(59,y,num(volts(n)),1,milk)
       a=volts(n)
       do i=0,min(available-1,103+extra_x/4)
          t=modulo(head-i-1,rewind_slots)+1; b=probe_trace(j,t)
          if(b<0)exit
          call line(x,y+6-6*a,x,y+6-6*b,lead_colour(mod(j-1,4)+1)); call box(x-4,y+6-6*b,5,1,lead_colour(mod(j-1,4)+1))
          a=b; x=x-4
       enddo
    enddo
    call box(493+extra_x,220,1,11*trace_rows,peach)
  end subroutine
  subroutine logic_dial(x,w,id,t)
    integer x,w,id
    character(*) t
    call keycap(1170+2*id,x,244,14,'-',blue)
    call center(x+w/2,248,t,1,milk)
    call keycap(1171+2*id,x+w-14,244,14,'+',blue)
  end subroutine
  subroutine inspect_device(n,msg)
    integer n,i,j,a,b
    character(*) msg
    a=0; b=0
    do i=1,rack%n
       do j=1,inputs(rack%c(i))
          if(wiring_map%net((2*i-2)*wiring_map%bank+j)==n) a=a+1
       enddo
       do j=1,outputs(rack%c(i))
          if(wiring_map%net((2*i-1)*wiring_map%bank+j)==n) b=b+1
       enddo
    enddo
    associate(p=>rack%c(test_pin))
      msg=trim(device(p%k))//' '//num(p%id)//'  '//merge('IN ','OUT',terminal<=wiring_map%bank)//&
           num(mod(terminal-1,wiring_map%bank)+1)//&
           merge(' HIGH',' LOW ',volts(n)==1)//'  '//num(a)//' IN '//num(b)//' OUT'
      if(b>1) msg=trim(msg)//' WIRED OR'
      if(p%k==g_count) msg=trim(msg)//' COUNT '//num(int(iand(bits(test_pin),15_8)))
      if(p%k==g_clock.or.p%k==g_timer) msg=trim(msg)//' TIME '//num(int(bits(test_pin)/2))//'/'//num(p%arg)
      if(p%k==g_pulse) msg=trim(msg)//' LEFT '//num(int(bits(test_pin)/32))
    end associate
  end subroutine
  subroutine media_strip
    integer j,k,p,h,f,n,i,v,c,a,y
    if(.not.allocated(freight%bin))return
    f=test_pin
    if(f<1.or.f>rack%n)return
    if(.not.transport(rack%c(f)%k))return
    h=3*f-1;k=rack%c(f)%k;p=position_of(bits(f))
    call panel_box(8,218,383,44,steelc,slate,ink)
    call stamp(16,225,device(k),1,peach)
    call stamp(16,237,'IN  '//num(freight%bin(h-1)%n),1,ice)
    call stamp(16,248,'OUT '//num(freight%bin(h+1)%n),1,mint)
    if(freight%bin(h)%n>0)then
       call box(97,222,168,35,paper)
       call box(97,222,4,4,slate)
       n=columns_of(freight%bin(h))
       a=min(max(0,n-80),max(0,p-41))
       call box(100+2*(p-a-1),223,3,33,orange)
       do i=1,min(80,n)
          v=holes(freight%bin(h),1,a+i)
          do j=1,channels(k)
             y=225+2*j
             if(channels(k)==8)y=223+3*j
             if(btest(v,j-1))call box(99+2*i,y,1,2,ink)
          enddo
       enddo
       call stamp(275,225,'POS '//num(p),1,milk)
       call stamp(275,237,'DATA '//num(holes(freight%bin(h),1,p)),1,mint)
    else
       call stamp(117,237,'HEAD EMPTY',1,frost)
    endif
    call stamp(275,248,merge('BLOCKED','B PAPER',btest(bits(f),29)),1,gold)
  end subroutine
  subroutine patch_console
    integer i,j,k,x,y,z,u,v,w,h,a,b,n,d,e
    character(76) msg
    character(54) wire_help
    character(62) field_issue
    character(15) field
    character(4),parameter :: faces(0:3)=[character(4)::'EAST','DOWN','WEST','UP']
    z=zoom; d=8-panx*z+z/2; e=46-pany*z+z/2
    pic=ink
    if(board%n>0) then
       call preview(board,8,46,cw,chh,.true.)
       do j=46,45+chh
          do i=8,7+cw
             pic(i,j)=mix(pic(i,j),ink,merge(35,110,live))
          enddo
       enddo
    else
       call box(8,46,cw,chh,deep)
       call frame(7,45,cw+2,chh+2,steelc)
       if(.not.live)call prepare_desk
    endif
    if(memory_error)then
       call stamp(14,60,'LOW MEMORY / SAVE YOUR CREATION AND RESTART',1,orange)
       return
    endif
    if(grid_on) then
       do x=8,7+cw,z
          do y=46,45+chh,z
             call dot(x,y,steelc)
             if(mod(x-8,4*z)==0.and.mod(y-46,4*z)==0) then
                call box(x-1,y,3,1,frost); call box(x,y-1,1,3,frost)
             endif
          enddo
       enddo
    endif
    n=0
    if(test_pin>0.and.test_pin<=rack%n) n=wiring_map%net((test_pin-1)*2*wiring_map%bank+terminal)
    if(.not.board%wiring%wide.and.(patch_width(rack,board%width)*z<cw.or.rack%rows*z<chh))then
       w=min(cw,(patch_width(rack,board%width)-panx)*z)
       h=min(chh,(rack%rows-pany+2)*z)
       call box(8+w,46,cw-w,chh,slate)
       call box(8,46+h,cw,chh-h,slate)
       call frame(8,46,w,h,frost)
       if(h+28<chh.and..not.live.and.rack%bench)call stamp(16,56+h,'EXTEND SHEET WITH X AND Y BELOW',1,frost)
    endif
    call loom(d,e,z,layer,n)
    if(.not.live) then
       do j=1,merge(nvisible,rack%n,viewport_valid)
          i=j
          if(viewport_valid)i=visible_parts(j)
          if(chosen(i)) call frame(d+rack%c(i)%x*z-z/2,e+rack%c(i)%y*z-z/2,z,z,lemon)
       enddo
       x=d+gx*z; y=e+gy*z
       if(pointing) then
          if(part_no>0.and.at_device(gx,gy)==0) call draw_chip(standard_chip(part_no,gx,gy),x,y,z,0,.true.)
          call frame(x-z/2,y-z/2,z,z,merge(red,ice,bad_drop))
       endif
       if(drag==7) call frame(d+min(ax,gx)*z-z/2,e+min(ay,gy)*z-z/2,(abs(ax-gx)+1)*z,(abs(ay-gy)+1)*z,lemon)
       if(anchor>0.and.anchor<=rack%n) then
          associate(p=>rack%c(anchor))
            call terminal_xy(p,.true.,pin_no,d+p%x*z,e+p%y*z,z,u,v)
          end associate
          call trace_wire(u,v,x,y,channel,bend,.false.,.true.,.false.,z)
       endif
    endif
    call mask_edges
    call box(0,0,sw,23,paper)
    call extra_tools
    if(live)then
       call stamp(8,8,merge('WORKBENCH  ','LOGIC WORKS',board%wiring%bench),1,ink)
    else
       call keycap(2000,7,4,79,'MUSIC HALL',brown,'H / MIDI IMPORT, SOUNDTRACK AND EXAMPLES')
    endif
    if(allocated(freight%bin))then
       call keycap(1902,90,4,88,'PAPER',teal,'STOCK, PUNCHING, MACHINE PINS AND CHUTES')
    else
       call stamp(89,8,short(board%info%name,15),1,brown)
    endif
    call keycap(1700,187,4,44,'MAP',teal,'F9 / NAVIGATE, NAME A DEVICE OR FOLLOW A WIRE')
    call lamp(239,11,merge(orange,teal,dirty))
    msg='PLACE PARTS. WIRE FROM A GOLD OUTPUT TO A BLUE INPUT.'
    if(fx_mono)msg='WIRE A SOLID OUTPUT PIN TO A HOLLOW INPUT PIN.'
    call keycap(farther,8,26,17,'-',blue); call keycap(closer,27,26,17,'+',blue)
    call keycap(scroll_left,46,26,16,'<',slate); call keycap(scroll_right,64,26,16,'>',slate)
    call keycap(scroll_up,82,26,19,'UP',slate); call keycap(scroll_down,103,26,19,'DN',slate)
    if(live) then
       call stamp(254,8,'LIVE   '//cap(ctx_bench,12,7)//' PAUSE',1,ink)
       call keycap(statistics,455,4,49,'STATS',brown)
       if(fx_mono)then
          call stamp(132,30,'TRACE A PIN    /    SOLID OUT   HOLLOW IN',1,mint)
       else
          call stamp(132,30,'TRACE A PIN    /    GOLD OUT   BLUE IN',1,mint)
       endif
       dock_x=extra_x
       call live_console
       dock_x=0; dock_y=extra_y
       msg='P PAUSE  . STEP  Z BACK  HOLD R RESET  M MUTE  F5 EDIT'
       if(.not.analysing) then
          call stamp(10,225,'SIGNAL MONITOR  /  SELECT ANALYSER AND CLICK PINS TO ADD TRACES',1,frost)
          call stamp(10,243,'SELECT A DEVICE TO SEE ITS SIGNAL AND CONNECTION COUNT.',1,ice)
          call media_strip
       endif
       if(n/=0) call inspect_device(n,msg)
    else
       call keycap(meta,252,4,39,'TITLE',brown)
       call keycap(keep,293,4,42,merge('SAVE*','SAVE ',dirty),teal)
       call keycap(copy_as,337,4,52,'SAVE AS',blue)
       call keycap(send,391,4,48,'EXPORT',blue)
       call keycap(go_back,441,4,62,'BACK',rust)
       call keycap(select_chip,127,26,45,'SELECT',merge(mint,blue,part_no==0),'V SELECT OR DRAG A BOX. SHIFT ADDS.')
       wire_help='W DRAG GOLD TO BLUE. RIGHT CLICK A PIN TO UNPLUG.'
       if(fx_mono)wire_help='W DRAG SOLID TO HOLLOW. RIGHT CLICK A PIN TO UNPLUG.'
       call keycap(wire_tool,174,26,42,'WIRE',merge(gold,blue,part_no==-1),wire_help)
       do i=1,4
          call keycap(1160+i,218+18*(i-1),16+10,16,num(i),lead_colour(i),'WIRE CHANNEL '//num(i))
          if(i==channel) call box(220+18*(i-1),41,12,1,milk)
       enddo
       call keycap(bend_key,291,26,41,merge('H-V-H','V-H-V',bend==0),teal,&
          merge('WIRE ACROSS, THEN UP OR DOWN, THEN ACROSS','WIRE UP OR DOWN, ACROSS, THEN UP OR DOWN ',bend==0))
       call keycap(spin,334,26,23,'R',blue,'ROTATE SELECTED DEVICE')
       call keycap(del_chip,359,26,33,'DEL',rust,'RIGHT CLICK A DEVICE TO REMOVE IT')
       dock_x=extra_x
       call parts_drawer
       call favourites
       dock_x=0; dock_y=extra_y
       call keycap(togglemode,8,220,50,'PARTS',blue,'P / BUILD THE PLAYABLE BAY')
       call keycap(earlier,60,220,39,'UNDO',slate); call keycap(later,101,220,39,'REDO',slate)
       call keycap(copy_parts,142,220,37,'COPY',blue); call keycap(paste_parts,181,220,43,'PASTE',blue)
       call keycap(duplicate_parts,226,220,37,'DUPE',blue)
       call keycap(cycle_layer,265,220,92,layers(layer),teal,'L / CHANGE WIRING VIEW')
       call keycap(lines_on,359,220,34,'GRID',slate)
       dock_x=extra_x
       call keycap(run_test,399,220,106,merge('RUN  F5 ','PLAY  F5',board%wiring%bench),mint,hgt=22)
       if(.not.board%wiring%bench) then
          call keycap(solve_now,399,245,50,'SOLVE',gold)
          call keycap(view_run,451,245,54,'WATCH',blue)
       else if(board%wiring%wide)then
          call keycap(1700,399,245,51,'MAP',teal,'FOLLOW CONNECTIONS OR JUMP TO A BOOKMARK')
          call keycap(1604,452,245,53,'FIT',blue,'SHOW ALL / SHIFT FOR THE SELECTION')
       else
          call keycap(stretch_x,399,245,52,'X '//num(patch_width(board%wiring,board%width)),blue,&
               'DOUBLE CIRCUIT WIDTH / SHIFT HALVES')
          call keycap(stretch_y,453,245,52,'Y '//num(board%wiring%rows),blue,'DOUBLE ROWS / SHIFT HALVES')
       endif
       dock_x=0
       i=findloc(chosen,.true.,dim=1)
       if(i>0.and.i<=rack%n) then
          associate(p=>rack%c(i))
            call stamp(9,248,device(p%k),1,peach)
            call logic_dial(91,62,1,faces(p%rot))
            if(p%k==g_voice)call keycap(2028,155,244,225,'SOUND / '//voice_name(knob(p,1)+1),teal)
            if(maximum(p%k)>1.and.p%k/=g_voice) then
               field='IN '//num(p%arg)
               if(transport(p%k))field=num(p%arg)//' T'
               if(transport(p%k).and.p%arg==1)field='EDGE'
               if(p%k==g_count) field=num(p%arg)//' BIT'
               if(p%k==g_tone) field=num(p%arg)//' HZ'
               if(any(p%k==[g_clock,g_delay,g_pulse,g_timer])) field=num(p%arg)//' T'
               if(any(p%k==[g_ray,g_near,g_beam])) field='LEN '//num(p%arg)
               call logic_dial(155,83,2,field)
            endif
            if(p%k==g_clock) call logic_dial(240,76,3,'HI '//num(p%duty))
            if(p%k==g_reader.or.p%k==g_tread)then
               call keycap(1902,242,244,68,'B STOCK',teal)
               call keycap(2029,313,244,78,head_mode(p%duty),gold,'STEP EDGES / LEGACY, NEXT CARD OR LOOP')
            else if(transport(p%k))then
               call keycap(1902,242,244,146,'B  STOCK AND PINS',teal)
            endif
            if(initial_limit(p)>0.and.p%k<g_reader) call logic_dial(317,76,4,'AT '//num(p%initial))
            msg=legend(p%k)
          end associate
       else
          call stamp(9,248,'CHIPS '//num(rack%n)//'    WIRES '//num(rack%m),1,frost)
          if(.not.board%wiring%bench) call stamp(238,248,status_of(sheet,editor_issue),1,mint)
       endif
       if(part_no==-1) msg='DRAG GOLD TO BLUE. USE THE SAME GATE FOR FEEDBACK. RIGHT CLICK TO CUT.'
       if(fx_mono.and.part_no==-1)then
          msg='DRAG SOLID TO HOLLOW. RIGHT CLICK A PIN TO CUT.'
          if(layer/=2)msg='PRESS L FOR ENGINEERING TO SEE THE PINS.'
       endif
       if(pointing.and.n/=0.and.part_no==0) call inspect_device(n,msg)
       field_issue=editor_issue
       if(field_issue/='')msg=field_issue
    endif
    dock_x=extra_x
    if(.not.live) call keycap(statistics,456,267,49,'STATS',slate,'VIEW RESOURCE USE AND WORKSPACE POSITION')
    dock_x=0; dock_y=0
    if(diagnostic) then
       if(occupied_regions<0)call count_regions
       call panel_box(11,49,348,80,frost,ink,blue)
       call stamp(17,115,'OCCUPIED 32 X 32 REGIONS '//num(occupied_regions),1,ice)
       call stamp(17,55,num(rack%n)//' DEVICES   '//num(rack%m)//' LEADS',1,milk)
       call stamp(17,65,'AT '//num(gx)//' / '//num(gy)//'    '//num(60*runs(lab_speed)/divs(lab_speed))//' HZ TARGET',1,ice)
       call stamp(17,75,'TAPE '//num(8*words_used*min(900,tape_budget/max(8,words_used*8))/1024)//' KIB',1,gold)
       call stamp(17,95,'STEP '//num(sample_tick)//' US    DRAW '//num(sample_render)//' US',1,ice)
       k=0
       if(wide_world)k=(terrain%mask+flags%mask+2)*12/1024
       call stamp(17,105,'CELLS INDEX '//num(k)//' KIB   REWIND '//num(available)//' / '//num(rewind_slots),1,mint)
       call stamp(17,85,'PARTS '//num(owned_bytes(rack)/1024)//' KIB   UNDO '//num(level_undo),1,peach)
    endif
    if(rack%n>16384.and..not.live.and..not.diagnostic) msg='LARGE PROJECT / CHECK STATS. SAVE BEFORE EXPANDING.'
    if(memory_error) msg='INSUFFICIENT MEMORY / SAVE YOUR WORK AND RESTART'
    if(tooltip/='') msg=tooltip
    call stamp(9,273+extra_y,short(msg,min(73,54+extra_x/6)),1,milk)
    call stamp(338+extra_x,273+extra_y,num(gx)//' / '//num(gy),1,sky)
  end subroutine
end module
