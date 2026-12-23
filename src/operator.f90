! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! A single operator seat. Physical events stop here. The same commands,
! editor transactions and game tick serve a keyboard and a pad.
module operator_station
  use controller
  use display
  use gamepads
  implicit none
  integer :: panel_page=0,row_no=1,slot_no=3,group_id=1,armed=0,clash=0,replace_key=0
  integer :: counts(511)=0,route(552)=0,repeat_age(36)=0,old_scene(12)=-1
  integer :: port_id=-1,remembered(32)=-1,disconnect_ticks=0,active_pin=0
  logical :: prev_pad(36)=.false.,blocked(36)=.false.
  logical :: input_blur=.false.,toggle_back=.false.,show_commands=.false.
  logical :: typing_pad=.false.,clear_armed=.false.,lower=.false.,pad_drag=.false.,cursor_pad=.false.
  logical :: capture=.false.,listen=.false.,typed_exchange=.false.,profile_dirty=.false.
  integer :: letter=1,insert_at=0,used=0,letter_limit=0,field_kind=0,command_no=1,port_before=0
  integer :: old_mouse(2)=-1000,beep_guard=0
  integer(8) :: rescue=-1
  logical :: rescued=.false.
  real :: fraction(2)=0.0
  character(72) :: station_note='',type_note=''
  character(1024) :: line_in=''
  character(32) :: field_name=''
  character(50),parameter :: key_rows="1234567890QWERTYUIOPASDFGHJKL-ZXCVBNM,./_+:?!'()@#"
  integer,parameter :: commands(*)=[keep,copy_as,meta,send,earlier,later,cut_parts,copy_parts,paste_parts,&
       duplicate_parts,trash,togglemode,select_chip,wire_tool,spin,cycle_layer,closer,farther,atlas,1604,go_back],&
       running_cmd(*)=[sim_hold,sim_step,sim_back,sim_rate,probe_key,clear_trace,cycle_layer,closer,farther,atlas,1604,sim_edit]
  character(12),parameter :: command_names(*)=[character(12)::'SAVE','SAVE AS','TITLE','EXPORT','UNDO','REDO',&
       'CUT','COPY','PASTE','DUPLICATE','DELETE','SWITCH MODE','SELECT','WIRE','ROTATE','OVERLAY','ZOOM IN','ZOOM OUT',&
       'MAP','FIT','LEAVE'], live_names(*)=[character(12)::'PAUSE / RUN','STEP','REWIND','SPEED','ANALYSER','CLEAR TRACES',&
       'OVERLAY','ZOOM IN','ZOOM OUT','MAP','FIT','EDIT']
contains
  include 'console.inc'
  include 'typewriter.inc'
  include 'routing.inc'
  subroutine station_start(test_only)
    logical,optional :: test_only
    logical ok
    if(writing.and.allocated(files%config))then
       if(len(files%config)>0)ok=decode_input(load_text(join(files%config,'operator.cfg'),4096))
    endif
    call pad_start(test_only)
    old_scene=scene_key()
  end subroutine
  subroutine store_input()
    logical ok
    if(.not.profile_dirty.or..not.writing)return
    ok=.false.
    if(allocated(files%config))then
       if(len(files%config)>0)then
          if(make_dir(files%config))ok=store_text(join(files%config,'operator.cfg'),encode_input(),.true.)
       endif
    endif
    if(ok)profile_dirty=.false.
    if(.not.ok)call tell('INPUT CHANGES FOR THIS SESSION ONLY')
  end subroutine
  subroutine station_end()
    call store_input
    call pad_finish
  end subroutine
  integer function context_id()result(g)
    g=ctx_nav
    if(panel_page>0.or.typing_pad.or.show_commands.or.question/=0.or.export_alert.or.dialog/=0)return
    if(settings_open)then
       if(lab_open)g=ctx_screen
    else if(paper_open)then
       if(paper_page==2.and..not.panel_mode.and.paper_field==0)g=ctx_punch
    else if(view==running)then
       g=merge(ctx_film,ctx_play,watching.or.replay>0)
    else if(view==workbench.and..not.atlas_open.and..not.panel_mode)then
       g=merge(ctx_bench,ctx_edit,live)
    endif
  end function
  function scene_key() result(s)
    integer s(12)
    s=[view,context_id(),merge(1,0,settings_open),merge(1,0,preview_mode),merge(paper_page,0,paper_open),&
       merge(1,0,atlas_open),question,merge(1,0,export_alert),panel_page,merge(1,0,typing_pad),&
       merge(1,0,show_commands),dialog]
  end function
  subroutine release_all()
    counts=0;route=0;held=.false.;hit=.false.;repeat_age=0;toggle_back=.false.
    blocked=prev_pad;latched=0
    call cancel_reset
  end subroutine
  subroutine change_context()
    integer s(12)
    s=scene_key()
    if(all(s==old_scene))return
    if(old_scene(1)/=view.or.old_scene(5)/=s(5).or.atlas_open)panel_mode=.false.
    if(.not.panel_mode)active_pin=0
    if(old_scene(1)/=view.or.s(5)/=0.or.old_scene(6)/=s(6))port_before=-1
    port_id=-1;focus=0;cursor_pad=.false.;fraction=0
    if(view<=size(remembered).and.view>0.and..not.paper_open.and..not.atlas_open.and.&
       .not.export_alert.and.question==0)port_id=remembered(view)
    if(export_alert)port_id=cancel
    if(view==workbench.and.panel_mode)port_id=port_before
    call release_all
    call buzz(0,0)
    old_scene=scene_key()
  end subroutine
  subroutine lose_operator()
    if(pad_drag.and.drag/=0)then
       if(drag/=5)call restore(before)
       drag=0;bad_drop=.false.
    endif
    if(drag_slider/=0.and.view==studio_mix.and.mix_visible)call commit_edit(.true.)
    drag_slider=0;pad_drag=.false.;capture=.false.;clash=0;armed=0;rescue=-1
    if(.not.settings_open)call focus_pause
    call release_all;call buzz(0,0)
    if(current_pad>0)units(current_pad)%neutral=.false.
  end subroutine
  subroutine seat_event(src,k,pressed,stamp)
    integer src,k,j
    logical pressed
    integer(8) stamp
    if(pressed)then
       if(k<=0.or.k>511.or.route(src)/=0)return
       route(src)=k;counts(k)=counts(k)+1
       if(counts(k)==1)call key_event(k,.true.,.false.,stamp)
    else
       j=route(src);if(j==0)return
       route(src)=0;counts(j)=max(0,counts(j)-1)
       if(counts(j)==0)call key_event(j,.false.,.false.,stamp)
    endif
  end subroutine
  subroutine physical_key(k,down_now,again,stamp)
    integer k,j,g,i
    logical down_now,again
    integer(8) stamp
    if(.not.down_now)then
       call seat_event(k,0,.false.,stamp);return
    endif
    if(again.or.input_blur)return
    pad_recent=.false.;cursor_pad=.false.
    if(k==69)then
       call classic_rescue;return
    endif
    if(panel_page>0)then
       call panel_key(k,.false.);return
    endif
    if(typing_pad)then
       call type_key(k,.false.);return
    endif
    if(k==61.and.dialog==0.and..not.preview_mode.and.drag==0)then
       call open_panel;return
    endif
    if(show_commands)then
       call command_key(k);return
    endif
    g=context_id();i=find_action(g,k,.false.)
    j=k
    if(typing.or.map_typing.or.paper_field/=0.or.command_down())i=0
    if(i>0)then
       j=defaults(1,first_act(g)+i-1)
       if(j==0)then
          call perform(g,i,.true.,stamp,k);return
       endif
    else if(.not.(typing.or.map_typing.or.paper_field/=0.or.command_down()))then
       if(any(defaults(1:2,first_act(g):first_act(g+1)-1)==k))return
    endif
    if(g==ctx_play.and.i==6.and.tuning(14)>0)then
       toggle_back=.not.toggle_back;return
    endif
    call seat_event(k,j,.true.,stamp)
  end subroutine
  subroutine classic_rescue()
    call release_all
    call store_input
    panel_page=0;capture=.false.;armed=0;clash=0;show_commands=.false.
    hit(69)=.true.
    call step_game
  end subroutine
  subroutine operator_pointer(x,y,button,edge,clicks,stamp)
    integer x,y,button,edge,clicks,k
    integer(8) stamp
    if(edge==0)then
       if(maxval(abs([x,y]-old_mouse))<3.and.pad_recent.and.drag==0)return
       old_mouse=[x,y]
    endif
    pad_recent=.false.;cursor_pad=.false.
    k=511+min(5,button)
    if(edge<0)then
       if(route(k)/=0)then
          call physical_key(k,.false.,.false.,stamp);return
       endif
    endif
    if(panel_page>0)then
       if(edge==1)call panel_click(x-(sw-512)/2,y-(sh-288)/2,button)
       return
    endif
    if(typing_pad.or.show_commands)return
    if(edge==1.and.find_action(context_id(),k,.false.)>0)then
       call physical_key(k,.true.,.false.,stamp);return
    endif
    if(pad_drag)return
    if(view==workbench.and..not.paper_open)then
       active_pin=0
       if(edge==1)panel_mode=.false.
    endif
    call point_mouse(x,y,button,edge,clicks)
  end subroutine
  subroutine station_tick(now)
    integer(8) now
    integer was_tube,was_phase,was_dead,was_view,pre
    call change_context
    if(input_requested)then
       call open_panel;call change_context
    endif
    if(refresh_pads)call discover_pads
    if(lost_pad)then
       call lose_operator;disconnect_ticks=210;lost_pad=.false.;pad_recent=.false.
    endif
    if(pad_changed)then
       prev_pad=.false.;blocked=.false.;pad_changed=.false.;rescue=-1
    endif
    disconnect_ticks=max(0,disconnect_ticks-1);beep_guard=max(0,beep_guard-1)
    was_tube=tube;was_phase=phase;was_dead=dead;was_view=view;pre=strike
    if(.not.input_blur.and.(dialog==0.or.typed_exchange))call poll_seat(now)
    if(panel_page==0.and..not.typing_pad.and..not.show_commands)then
       if(toggle_back.and.reset_allowed().and..not.input_blur)hit(kz)=.true.
       if(all(scene_key()==old_scene))then
          call step_game(now)
       else
          hit=.false.;sound=0
       endif
    else
       sound=0;hit=.false.
    endif
    if(pad_recent.and.beep_guard==0)then
       if(was_view==running.and..not.watching.and.replay==0.and..not.toggle_back.and..not.held(kz))then
          if(dead>was_dead.or.tube>was_tube.or.(phase>0.and.was_phase==0).or.view==cleared)then
             call buzz(60,90);beep_guard=12
          endif
       endif
       if(paper_open.and.strike>pre)then
          call buzz(32,32);beep_guard=6
       endif
    endif
    if(pad_recent.and..not.typing_pad.and.panel_page==0)then
       if(dialog/=0.and..not.typed_exchange)call open_type(4)
       if(paper_field/=0.and..not.typing_pad)call open_type(2)
       if(map_typing.and..not.typing_pad)call open_type(3)
       if(details_message/='')then
          call open_type(5)
       endif
    endif
    call change_context
  end subroutine
  subroutine poll_seat(now)
    integer(8) now
    logical b(36),edge(36)
    integer j,k,i,g
    do i=1,size(units)
       call sample_unit(units(i),b)
       if(i==current_pad.or.current_pad==0)cycle
       if(.not.any(prev_pad).and.b(7).and..not.capture.and.panel_page==0)then
          call select_unit(i);call release_all;return
       endif
    enddo
    if(current_pad==0.or.pad_changed)return
    b=units(current_pad)%down
    blocked=blocked.and.b;edge=b.and..not.prev_pad.and..not.blocked
    prev_pad=b
    if(b(5).and.b(7))then
       if(rescue==-1)then
          rescue=now;rescued=.false.;call release_all
       endif
       if(.not.rescued.and.now-rescue>=1200000000_8)then
          call classic_rescue;rescued=.true.
       endif
       if(rescue>=0.and.now-rescue>=3500000000_8)then
          call open_panel;rescue=-2
       endif
       return
    endif
    if(rescue/=-1)then
       rescue=-1;call release_all;return
    endif
    do j=1,36
       if(.not.b(j))then
          repeat_age(j)=0
          if(route(516+j)/=0)call seat_event(516+j,0,.false.,now)
       endif
    enddo
    if(any(edge))then
       if(.not.pad_recent.and.drag/=0.and..not.pad_drag)return
       pad_recent=.true.;disconnect_ticks=0;key_mode=.true.
    endif
    if(capture.and..not.any(b))listen=.true.
    g=context_id()
    do j=1,36
       if(.not.b(j).or.blocked(j))cycle
       repeat_age(j)=min(999999,repeat_age(j)+1)
       if(.not.edge(j))then
          if(repeat_age(j)<=tuning(12).or.mod(repeat_age(j)-tuning(12)-1,tuning(13))/=0)cycle
          if(capture.or.clash/=0)cycle
       endif
       if(panel_page>0.or.typing_pad.or.show_commands)then
          if(.not.edge(j).and..not.any(j==[12,13,14,15,27,28,29,30,10,11]))cycle
          k=fixed_key(j)
          if(panel_page>0)then
             call panel_key(j,.true.)
          else if(typing_pad)then
             call type_key(k,.true.)
          else
             call command_key(k)
          endif
       else
          i=find_action(g,j,.true.)
          if(i==0)cycle
          if(.not.edge(j).and.(i>4.or.g==ctx_play.or.g==ctx_film))then
             if(.not.(g==ctx_screen.and.i>=14.and.i<=15))cycle
          endif
          call perform(g,i,edge(j),now,516+j)
       endif
       if(any(scene_key()/=old_scene))exit
    enddo
    if(pad_drag)then
       if(.not.any(b.and..not.blocked.and.pad_for(g,5)))call end_drag
    endif
    if(g==ctx_edit.or.g==ctx_bench)call fine_cursor
  end subroutine
  function pad_for(g,i) result(mask)
    integer g,i,j
    logical mask(36)
    do j=1,36
       mask(j)=find_action(g,j,.true.)==i
    enddo
  end function
end module
