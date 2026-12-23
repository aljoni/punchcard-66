! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
  subroutine desk_enter
    integer j,stat
    if(view==studio_mix)then
       if(music_chip==0)return
       if(allocated(mix_racks))deallocate(mix_racks)
       associate(r=>board%wiring)
         allocate(mix_racks(count(r%c(:r%n)%k==g_voice)),stat=stat)
         if(stat/=0)then
            call tell('NOT ENOUGH MEMORY TO OPEN CONSOLE');return
         endif
         mix_racks=pack([(j,j=1,r%n)],r%c(:r%n)%k==g_voice)
       end associate
       j=findloc(mix_racks,music_chip,dim=1)
    else if(view==smf_view)then
       j=music_section
    else
       desk_solo=0;desk_mute=0;j=desk_row
    endif
    if(strip_count()<1)then
       call tell('NO SYNTHESISER RACK IN THIS MACHINE');return
    endif
    mix_visible=.true.;first_strip=1+4*((j-1)/4);nports=0;focus=0
  end subroutine
  subroutine slider_mouse(id)
    integer id,value
    if(id==2219)then
       if(view/=smf_view.or.end_tick<1)return
       call cue_to(int(max(0,min(468,mx-dock_x-22))*int(end_tick-1,8)/468))
    else
       value=min(31,max(0,nint((159-my+dock_y)*31./42.)))
       if(id==2354)then
          call all_strips(1,value)
       else
          call adjust_strip(first_strip+id-2350,8,value)
       endif
    endif
  end subroutine
  subroutine adjust_strip(j,op,value)
    integer j,op,value,d
    type(chip) p
    if(j<1.or.j>strip_count())return
    p=strip_read(j);d=merge(1,-1,mod(op,2)==1)
    select case(op)
    case(0,1)
       call set_knob(p,7,knob(p,7)+d)
    case(2,3)
       call set_knob(p,8,knob(p,8)+d)
    case(4)
       p%initial=ieor(p%initial,2**mute_bit)
    case(5)
       p%initial=ieor(p%initial,2**solo_bit)
    case(6,7)
       call recall_patch(p,1+modulo(knob(p,1)+d,instrument_count))
    case(8)
       call set_knob(p,7,value)
    case(9)
       call normal_strip(j,p)
    end select
    if(view==studio_mix.and.drag_slider==0)call edit_begin
    call strip_write(j,p)
    if(view==studio_mix.and.drag_slider==0)call commit_edit(.true.)
  end subroutine
  subroutine normal_strip(j,p)
    integer j,pan
    type(chip) p,default
    pan=16
    if(view==smf_view)pan=draft_midi%desk(j)%pan
    call set_patch(default,knob(p,1)+1,60,2)
    call set_knob(p,7,knob(default,7));call set_knob(p,8,pan)
    p%initial=ibclr(ibclr(p%initial,mute_bit),solo_bit)
  end subroutine
  subroutine all_strips(op,value)
    integer op,value,j
    type(chip) p
    if(view==studio_mix.and.drag_slider==0)call edit_begin
    do j=1,strip_count()
       p=strip_read(j)
       select case(op)
       case(1)
          call set_master(p,value)
       case(2)
          call normal_strip(j,p);call set_master(p,31)
       case(3)
          p%initial=ibclr(p%initial,clear_bit)
          if(value==1)p%initial=ibset(p%initial,clear_bit)
       end select
       call strip_write(j,p)
    enddo
    if(view==studio_mix.and.drag_slider==0)call commit_edit(.true.)
  end subroutine
  subroutine console_key(id)
    integer id,i,j,k,n,d,start,op
    type(chip) p
    logical active
    n=strip_count()
    j=music_section;start=1+4*((j-1)/4)
    d=merge(1,-1,mod(id,2)==1)
    select case(id)
    case(2200:2202)
       studio_page=id-2199;focus=0;nports=0
    case(2203,2204)
       draft_midi%desk(:n)%enabled=id==2203
       import_choices%part=0;import_choices%channel=0;take_only=0
       call update_press(.false.)
    case(2205)
       call desk_enter
    case(2206,2207)
       if(mix_visible)then
          first_strip=1+4*modulo((first_strip-1)/4+d,(n+3)/4)
       else
          music_section=1+4*modulo((j-1)/4+d,(n+3)/4)
       endif
    case(2208,2209)
       call adjust_strip(j,6+mod(id,2),0)
    case(2210:2219)
       if(end_tick==0)then
          call tell(report_midi%issue);return
       endif
       i=max(at_tick,seek_tick)
       select case(id)
       case(2210)
          if(i>=end_tick)call cue_to(0)
          rolling=.not.rolling
       case(2211)
          rolling=.false.;take_only=0;call clear_cues
          if(punch_loop)call cue_to(mark_in)
       case(2212)
          call cue_to(0);rolling=.true.
       case(2213,2214)
          call cue_to(i+merge(-1,1,id==2213)*merge(1,60,shift_down()))
       case(2215)
          mark_in=min(i,end_tick-1)
          if(mark_in>=mark_out)mark_out=end_tick
       case(2216)
          mark_out=min(end_tick,max(i,mark_in+1))
       case(2217)
          punch_loop=.not.punch_loop
          if(punch_loop.and.(i<mark_in.or.i>=mark_out))call cue_to(mark_in)
       case(2218)
          if(take_only==0.and.(.not.draft_midi%desk(j)%enabled.or..not.any(report_midi%seat(:report_midi%lanes)==j)))then
             call tell('ENABLE THIS PART OR CLEAR TRACK FILTERS FIRST');return
          endif
          take_only=merge(0,j,take_only/=0)
          call clear_cues;call cue_to(0);rolling=.true.
       case(2219)
          call cue_to(min(end_tick-1,i+max(1,end_tick/16)))
       end select
    case(2220:2223)
       call adjust_strip(j,id-2220,0)
    case(2224,2225)
       associate(part=>draft_midi%desk(j))
         part%offset=min(48,max(-48,part%offset+d))
       end associate
       call update_press(.false.)
    case(2226,2227)
       active=.not.draft_midi%desk(j)%enabled
       do k=1,n
          associate(s=>draft_midi%desk)
            if(id==2226.and.s(k)%track/=s(j)%track)cycle
            if(id==2227.and.s(k)%channel/=s(j)%channel)cycle
            s(k)%enabled=active
          end associate
       enddo
       take_only=0;call update_press(.false.)
    case(2228)
       call adjust_strip(j,9,0);draft_midi%desk(j)%offset=0;call update_press(.false.)
    case(2229)
       if(n==0)return
       p=strip_read(1)
       call all_strips(3,merge(0,1,btest(p%initial,clear_bit)))
    case(2230:2245)
       i=start+mod(id-2230,4)
       if(i>n)return
       music_section=i
       select case((id-2230)/4)
       case(1)
          draft_midi%desk(i)%enabled=.not.draft_midi%desk(i)%enabled
          take_only=0;call update_press(.false.)
       case(2,3)
          call adjust_strip(i,merge(4,5,id<2242),0)
       end select
    case(2246,2247)
       p=strip_read(first_strip)
       call all_strips(1,master_step(p)+d)
    case(2248)
       call all_strips(2,0)
    case(2249)
       call ask(2249,'SAVE THIS MIX AS YOUR '//trim(venue_name(venue))//' ROOM?')
    case(2250:2289)
       i=first_strip+(id-2250)/10;op=mod(id,10)
       call adjust_strip(i,op,0)
    case(2290)
       cue_pause=.not.cue_pause
    case(2350:2354)
       if(id==2354)then
          p=strip_read(first_strip)
          call all_strips(1,mod(master_step(p)+1,32))
       else
          call adjust_strip(first_strip+id-2350,1,0)
       endif
    end select
  end subroutine
