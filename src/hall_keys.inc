! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
  subroutine music_back
    if(drag_slider/=0.and.view==studio_mix.and.mix_visible)call commit_edit(.true.)
    drag_slider=0
    if(mix_visible)then
       mix_visible=.false.;focus=0;nports=0;return
    endif
    select case(view)
    case(music_hall)
       cue_pause=.false.;desk_solo=0;desk_mute=0;listen_choice=-1
       if(hall_from==workbench)preview_valid=.false.
       call show_screen(hall_from)
    case(studio_mix)
       audition=0
       if(music_chip==0)then
          draft_midi%desk(music_section)%sound=voice_edit
          cue_at(1:)=-1;warning_key=0
          call show_screen(smf_view)
       else
          call show_screen(workbench)
       endif
    case(smf_view)
       call close_press;call show_screen(import_source)
    end select
    focus=0;nports=0
  end subroutine
  subroutine open_music
    hall_from=view;venue=current_venue();hall_page=1;listen_choice=-1
    hall_status='';warning_key=0
    if(stage_number/=venue.or.house_choice/=assignments(venue))call start_score(venue,assignments(venue))
    call show_screen(music_hall)
  end subroutine
  subroutine midi_file(path)
    character(*) path
    character(65) issue
    dialog=0
    call parse_smf(load_text(path,midi_bytes),draft_midi,issue)
    if(issue/='')then
       draft_midi=transcription();call tell(issue);return
    endif
    import_choices=choices_music(timing=clock_auto);music_section=1
    clock_details=.false.;manual_period=5
    rolling=.false.;take_only=0;studio_page=1;mix_visible=.false.;at_tick=0;seek_tick=-1
    call update_press(.true.)
    warning_key=0;focus=0;nports=0
    call show_screen(smf_view)
  end subroutine
  subroutine music_copy(b,from)
    type(layout) b
    integer from
    if(from==workbench)then
       clip=b%wiring
       call show_screen(workbench)
       part_no=0;patching_mode=.true.;preview_valid=.false.
       call tell('MACHINE COPIED / POINT TO SPACE AND PASTE')
    else
       if(recovery.or.dirty)then
          call tell('SAVE OR RECOVER YOUR CURRENT PROJECT FIRST');return
       endif
       call blank_job;call begin_panel
       job%bays(1)%plan=b
       call setup_board;call changed
       part_no=0;group_no=6;test_pin=1
       call tell('EDITABLE COPY / F5 RUN / SELECT A SYNTH FOR SOUND')
    endif
    listen_choice=-1;desk_solo=0;desk_mute=0;cue_pause=.false.
  end subroutine
  subroutine confirm_music(id)
    integer id
    hall_status='';listen_choice=-1
    select case(id)
    case(2010)
       assignments(venue)=house(venue)
       hall_status='FACTORY RESTORED / PERSONAL COPY KEPT'
    case(2011)
       assignments=house;hall_status='ALL FACTORY ROOMS RESTORED / COPIES KEPT'
    case(2249)
       call assign_stage(score)
       if(stage_number/=-1)return
       mix_visible=.false.
    case(2012)
       call assign_stage(board)
       if(stage_number/=-1)return
    end select
    call keep_music
    call start_score(venue,assignments(venue))
  end subroutine
  subroutine hall_action(id)
    integer id,i,j,d,n,k,v
    type(layout) new_plan
    if(id>=2200)then
       call console_key(id);return
    endif
    if(id==go_back)then
       call music_back;return
    endif
    i=0
    if(allocated(orchestration%instruments))i=size(orchestration%instruments)
    n=0
    if(i>0)n=orchestration%instruments(desk_row)
    d=merge(-1,1,mod(id,2)==0)
    select case(id)
    case(2000)
       call open_music
    case(2001:2003)
       hall_page=id-2000;hall_status=''
    case(2004,2005)
       venue=1+modulo(venue-1+d,5);listen_choice=-1;hall_status=''
       call start_score(venue,assignments(venue))
    case(2006,2007)
       listen_choice=modulo(house_choice-1+d,room_count)+1
       call start_score(venue,listen_choice)
       hall_status='PREVIEW / USE HERE TO KEEP THIS PROGRAMME'
    case(2008)
       assignments(venue)=house_choice;listen_choice=-1
       hall_status='ASSIGNED TO '//venue_name(venue);call keep_music
    case(2009)
       call music_copy(score,hall_from)
    case(2010)
       call ask(id,'RESTORE THIS FACTORY ROOM? SAVED COPIES ARE KEPT.')
    case(2011)
       call ask(id,'RESTORE ALL FACTORY ROOMS? SAVED COPIES ARE KEPT.')
    case(2012)
       if(hall_from==workbench)call ask(id,'COPY BOARD TO '//trim(venue_name(venue))//' AND REPLACE ITS MUSIC?')
    case(2013)
       listen_choice=0;call start_score(venue,0)
    case(2014)
       cue_pause=.not.cue_pause
    case(2015)
       call start_score(venue,house_choice)
    case(2016,2017)
       if(i>0)desk_row=1+modulo(desk_row-1+d,i)
    case(2018)
       desk_solo=merge(n,0,desk_solo/=n);desk_mute=0
    case(2019)
       desk_mute=merge(n,0,desk_mute/=n);desk_solo=0
    case(2020:2025)
       j=1+(id-2020)/2;levels(j)=min(100,max(0,levels(j)+d*5))
       if(levels(j)<5.and.d<0)levels(j)=0
       call keep_music
    case(2026)
       mute=1-mute;call persist(.true.)
    case(2027)
       if(hall_from/=workbench.and.(dirty.or.recovery))then
          call tell('SAVE OR RECOVER YOUR CURRENT PROJECT FIRST');return
       endif
       import_source=music_hall;dialog=3
    case(2028)
       j=findloc(chosen,.true.,dim=1)
       if(j<1.or.j>board%wiring%n)return
       if(board%wiring%c(j)%k/=g_voice)return
       music_chip=j;voice_edit=board%wiring%c(j);audition=0;call show_screen(studio_mix)
    case(2029)
       j=findloc(chosen,.true.,dim=1)
       if(j<1.or.j>board%wiring%n)return
       associate(p=>board%wiring%c(j))
         if(p%k/=g_reader.and.p%k/=g_tread)return
         call edit_begin
         p%duty=mod(p%duty,3)+1
       end associate
       call commit_edit(.true.)
    case(2030,2031)
       visitor=max(0,min(max(0,ensemble%n-1),visitor+d))
       visitor_face=d;walk_offset=-d*46
       if(ensemble%n>0)then
          k=visitor+1
          if(ensemble%c(k)%k==g_voice)desk_row=findloc(orchestration%instruments,k,dim=1)
       endif
    case(2032)
       if(ensemble%n<1)return
       k=visitor+1
       if(any(ensemble%c(k)%k==[g_key,g_button]))then
          stage_manual(k)=1
       else if(ensemble%c(k)%k==g_voice)then
          desk_solo=merge(0,k,desk_solo==k);desk_mute=0
       else
          do j=1,ensemble%m
             if(orchestration%a(j)==k)then
                visitor=orchestration%b(j)-1;return
             endif
          enddo
          hall_status='NO OUTGOING WIRE / TRY THE ADJACENT CABINET'
       endif
    case(2033)
       hall_page=4
    case(2034)
       hall_page=5
    case(2036)
       hall_page=6
    case(2037)
       reader_fx=.not.reader_fx;call keep_music
    case(2035)
       levels(1)=merge(0,65,levels(1)>0);call keep_music
    case(2040:2071)
       j=1+(id-2040)/2
       if(music_chip==0.and.j==3)then
          call tell('READER CODE FOLLOWS THE CHOSEN PAPER');return
       endif
       if(music_chip/=0)call edit_begin
       associate(p=>voice_edit)
         v=modulo(knob(p,j)+d,knob_top(j)+1)
         if(j==1)then
            call recall_patch(p,v+1)
         else
            call set_knob(p,j,v)
         endif
       end associate
       if(music_chip/=0)then
          board%wiring%c(music_chip)=voice_edit
          call commit_edit(.true.)
       endif
       call audition_note(1)
    case(2072:2083)
       call audition_note(id-2071)
    case(2100:2115)
       warning_key=0
       associate(o=>import_choices)
         select case((id-2100)/2)
         case(0)
            o%part=modulo(o%part+d,draft_midi%tracks+1)
         case(1)
            o%channel=modulo(o%channel+d,17)
         case(2)
            music_section=1+modulo(music_section-1+d,draft_midi%seats)
         case(3)
            o%transpose=max(-48,min(48,o%transpose+d))
         case(4)
            manual_period=max(2,min(clock_max,o%period+d))
            o%period=manual_period;o%timing=clock_manual
         case(5)
            o%speed=max(25,min(300,o%speed+d*5))
         case(6)
            o%strip=.not.o%strip
         case(7)
            o%cycle=.not.o%cycle
         end select
       end associate
       if(id<2104.or.id>2105)call update_press(id>=2108)
    case(2120:2123)
       import_choices%timing=id-2119
       if(import_choices%timing==clock_manual)import_choices%period=manual_period
       clock_details=.false.;call update_press(.true.)
    case(2124)
       clock_details=.not.clock_details
    case(2117)
       music_chip=0;voice_edit=draft_midi%desk(music_section)%sound
       voice_edit%id=1;call set_knob(voice_edit,3,merge(3,2,import_choices%strip))
       audition=0;call show_screen(studio_mix)
    case(2116)
       if(report_midi%issue/='')then
          call tell(report_midi%issue);return
       endif
       if(warning_key==0.and.(report_midi%lanes>24.or.report_midi%width>8000))then
          warning_key=1;call tell('LARGE MACHINE / PRESS BUILD AGAIN OR BACK TO CANCEL');return
       endif
       call compile_smf(draft_midi,import_choices,report_midi,new_plan)
       if(report_midi%issue/='')then
          call tell(report_midi%issue);return
       endif
       j=import_source
       if(j==music_hall)j=hall_from
       call music_copy(new_plan,j)
       if(view/=smf_view)call close_press
    end select
  end subroutine
  subroutine audition_note(j)
    integer j
    audition_key=j;audition=31
    audition_chip=voice_edit
    call set_knob(audition_chip,3,0)
    call release_bus(preview_bus)
  end subroutine
  subroutine hall_keyboard(dx,dy,accept)
    integer dx,dy
    logical accept
    if(hit(esc))then
       call music_back;return
    endif
    if(view==smf_view.and.hit(space))then
       call console_key(2210);return
    endif
    if(view==smf_view.and.hit(74))then
       call console_key(2212);return
    endif
    walk_offset=walk_offset-sign(min(3,abs(walk_offset)),walk_offset)
    if(view==music_hall.and.hall_page==4)then
       if(hit(ka))call action(2030)
       if(hit(kd))call action(2031)
       if(hit(ke))call action(2032)
       if(hit(ka).or.hit(kd).or.hit(ke))return
    endif
    if(nports==0.or.port_view/=view)return
    if(hit(43).or.dx/=0.or.dy/=0)then
       focus=1+modulo(max(0,focus-1)+merge(-1,1,dx+dy<0.or.shift_down()),nports)
       key_mode=.true.
    endif
    if(accept.and.focus>=1.and.focus<=nports)call action(ports(1,focus))
  end subroutine
