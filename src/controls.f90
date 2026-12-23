! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
module studio_controls
  use bandstand
  use bindings
  implicit none
  ! Physical SDL scancodes. Edge pulses survive until a simulation tick.
  logical :: held(0:511)=.false.,hit(0:511)=.false.
  integer,parameter :: ka=4,kd=7,ke=8,kh=11,km=16,kr=21,ks=22,kw=26,kx=27,kz=29, &
       enter=40,esc=41,space=44,fkey=9,right=79,left=80,down=81,up=82
  integer :: sound=0
  integer :: ports(5,128),nports=0,focus=0,port_view=0
  character(65) :: tooltip=''
  logical :: key_mode=.false.
  logical :: paper_open=.false.,paper_armed=.false.,paper_tray=.false.,pen_dirty=.false.
  integer :: feed_unit=0,bag_no=1,other_bag=0,tray_no=1,card_no=1,hole_col=1,hole_row=1,hole_zoom=1
  integer :: paper_page=1,target_bin=1,sheet_left=0,paper_field=0,paper_cursor=0,draw_tool=0,strike=0
  character(24) :: paper_text=''
contains
  include 'stock_controls.inc'
  include 'hall_keys.inc'
  include 'mix_keys.inc'
  logical function reset_allowed()
    reset_allowed=.not.paper_open.and.((view==running.and..not.watching.and.replay==0).or. &
         (view==workbench.and.live.and..not.atlas_open)).and..not.settings_open.and. &
         dialog==0.and.question==0.and..not.export_alert
  end function
  subroutine sample_reset(stamp_ns)
    integer(8),intent(in) :: stamp_ns
    integer(8) dt
    if(.not.reset_allowed())then
       call cancel_reset
    else if(reset_start>=0)then
       dt=max(0_8,stamp_ns-reset_start)
       if(dt>=reset_delay)then
          reset_ready=.true.; reset_start=-1; reset_percent=0
       else
          reset_percent=1+int(99*dt/reset_delay)
       endif
    endif
  end subroutine
  subroutine key_event(code,pressed,repeated,stamp_ns)
    integer,intent(in) :: code
    logical,intent(in) :: pressed,repeated
    integer(8),intent(in) :: stamp_ns
    if(pressed)then
       if(.not.held(code).and..not.repeated)then
          hit(code)=.true.
          if(code==kr.and.reset_allowed().and..not.reset_ready)reset_start=stamp_ns
       endif
    else if(code==kr)then
       ! A release may arrive between ticks. Measure it before clearing the press.
       call sample_reset(stamp_ns)
       reset_start=-1; reset_percent=0
    endif
    held(code)=pressed
  end subroutine
  logical function command_down()
    command_down=held(224).or.held(228).or.held(227).or.held(231).or.any(hit([224,228,227,231]))
  end function
  logical function shift_down()
    shift_down=held(225).or.held(229).or.hit(225).or.hit(229)
  end function
  subroutine open_settings
    if(typing.or.question/=0.or.export_alert.or.dialog/=0.or.drag/=0)return
    call cancel_reset
    settings_open=.true.; proposal=config; display_row=1; nports=0
    display_note='ARROWS CHANGE VALUES. ENTER TO APPLY. ESC TO CANCEL.'
    pointing=.false.; focus=0
  end subroutine
  integer function area_now()
    area_now=1
    if(any(view==[running,paused,cleared,custom_end]))area_now=2
    if(view==workbench)area_now=merge(4,3,patching_mode.or.live)
  end function
  subroutine persist_monitors
    logical saved_ok
    if(.not.writing)return
    saved_ok=.false.
    if(allocated(files%config))then
       if(len(files%config)>0)then
          if(make_dir(files%config))saved_ok=store_text(join(files%config,'phosphor.cfg'),pack_screens(screens),.true.)
       endif
    endif
    if(.not.saved_ok)call tell('EFFECTS FOR THIS SESSION ONLY / CHECK WRITE ACCESS')
  end subroutine
  subroutine visual_keys
    integer n
    if(hit(esc))then
       call settings_action(1602);return
    else if(hit(enter))then
       call settings_action(1601);return
    endif
    if(hit(43))call tune_dial(2001+mod(lab_area,4))
    if(hit(15))call tune_dial(2000)
    if(hit(19))call tune_dial(2009)
    if(hit(6))call tune_dial(2010)
    if(hit(ks))call tune_dial(2011)
    if(hit(47))lab_split=max(5,lab_split-5)
    if(hit(48))lab_split=min(95,lab_split+5)
    if(hit(kr))call tune_dial(2012)
    if(hit(75))call tune_dial(2007)
    if(hit(78))call tune_dial(2008)
    if(hit(down))lab_row=mod(lab_row+1,7)
    if(hit(up))lab_row=modulo(lab_row-1,7)
    n=merge(2005,2020+lab_row,lab_row==0)
    if(hit(left))call tune_dial(n)
    if(hit(right))call tune_dial(n+merge(1,10,lab_row==0))
  end subroutine
  subroutine settings_action(id)
    integer id,j
    if(lab_open)then
       if(id==1601.or.id==1602)then
          if(id==1601)then
             screens=fx_trial;call persist_monitors
          endif
          lab_open=.false.;lab_drag=.false.;nports=0;call cut_video
          settings_open=.false.
       else
          call tune_dial(id)
       endif
       return
    endif
    if(preview_mode) then
       if(id==1601)screen_request=2
       if(id==1602)screen_request=3
       return
    endif
    select case(id)
    case(1601)
       screen_request=1
    case(1602)
       settings_open=.false.; nports=0
    case(1606)
       input_requested=.true.
    case(1605)
       call enter_lab(area_now());nports=0
    case(1603)
       proposal=[1,7,7,7,1,1]
    case(1611:1616,1621:1626)
       j=mod(id,10); display_row=j
       proposal(j)=1+modulo(proposal(j)-1+merge(1,-1,id>1620),choices(j))
    end select
  end subroutine
  logical function on_sheet()
    integer w,h
    on_sheet=.false.
    if(.not.inside(canvas_x,canvas_y,cw,chh))return
    w=board%width; h=14
    if(patching_mode) then
       w=patch_width(board%wiring,w); h=board%wiring%rows
       if(live.and.analysing.and.my>=218+extra_y-11*(trace_rows-4))return
    endif
    on_sheet=(mx-canvas_x)/zoom+panx<w.and.(my-canvas_y)/zoom+pany<h+2
    if(board%wiring%wide)on_sheet=within(panx+(mx-canvas_x)/zoom,pany+(my-canvas_y)/zoom)
  end function
  subroutine ask(id,message)
    integer id
    character(*) message
    question=id; prompt=message; focus=0; toast_ticks=0; typing=.false.
  end subroutine
  subroutine request_close
    if(paper_open)call close_stock
    export_alert=.false.
    if(dirty.or.view==details) then
       call ask(close_game,'QUIT AND DISCARD UNSAVED CHANGES?')
    else
       quit=.true.
    endif
  end subroutine
  subroutine confirm(yes)
    logical yes
    integer q
    q=question; question=0; focus=0
    typing=view==details
    if(.not.yes) return
    select case(q)
    case(2010:2012,2249)
       call confirm_music(q)
    case(delete_it)
       call erase_item
    case(discard_recovery)
       call clear_recovery
    case(remove_bay)
       call deck_change(q)
    case(go_back,close_game)
       if(dirty) call clear_recovery
       dirty=.false.
       if(q==close_game) then
          quit=.true.
       else
          call show_screen(studio_home)
       endif
    end select
  end subroutine
  subroutine choose_row(row_no)
    integer row_no
    if(matches==0) return
    pick=max(1,min(matches,row_no)); look=1
    call preview_file
  end subroutine
  subroutine action(id)
    integer id,k
    logical ok,bak
    character(72) err
    if(dialog/=0) return
    if(export_alert) then
       if(.not.any(id==[proceed_export,check_instead,test_instead,cancel])) return
       export_alert=.false.
       if(id==cancel) return
       if(id==proceed_export) then
          dialog=2; return
       endif
       if(view==library) call read_selected
       if(job%collection) then
          if(view==library) call open_builder
          do k=1,job%n
             if(verification(job%bays(k))<=unknown_bay) exit
          enddo
          book_row=min(k,job%n)
          if(id==test_instead) then
             call start_custom(binder,.false.)
          else
             which=book_row; call set_active
             call new_checks
             if(fault(sheet%plan)/='') search_status=invalid
             call show_screen(solver_view)
          endif
       else
          if(view==library) then
             call begin_panel; call setup_board
          endif
          if(id==test_instead) then
             call start_custom(workbench,.false.)
          else
             proof_at=0; call show_screen(solver_view)
          endif
       endif
       return
    endif
    if(question/=0) then
       if(id==apply.or.id==cancel) call confirm(id==apply)
       return
    endif
    if((id>=2000.and.id<=2399).or.(view>=music_hall.and.id==go_back))then
       if(drag/=0.or.live)return
       call hall_action(id);editor_sound=9
       if(view==smf_view.and.rolling.and.any(id==[2210,2212,2218]))editor_sound=0
       return
    endif
    if(view==workbench.and.id>=1700.and.id<1730)then
       call cancel_reset
       if(drag==0)call map_action(id)
       return
    endif
    if(drag>=6) call patch_end
    if(id==1902)then
       call open_stock;return
    endif
    if(drag/=0) call stroke_end
    toast_ticks=0; editor_sound=9; focus=0
    if(view==studio_home.and.recovery.and.id/=recover_work.and.id/=discard_recovery.and.&
         id/=go_back.and.id/=handbook) then
       call tell('RESTORE OR DISCARD THE RECOVERY COPY FIRST'); return
    endif
    if(view==workbench.and.patching_mode) then
       if(id/=bend_key.and.(id<1161.or.id>1164)) anchor=0
       if(live.and.id/=1600.and.id/=1604.and.id/=statistics.and.id/=sim_edit.and.id/=go_back.and. &
          id/=run_test.and.id/=cycle_layer.and. &
          (id<sim_hold.or.id>clear_trace).and.id/=probe_key.and.id/=closer.and.id/=farther.and. &
          (id<scroll_left.or.id>scroll_down)) return
       if(id>=cut_parts.and.id<=trash) then
          call patch_edit(id); return
       endif
       if(id==earlier.or.id==later) call forget_probes
    endif
    if(any(id==[sim_hold,sim_step,sim_back,sim_reset,sim_edit,run_test]))call cancel_reset
    select case(id)
    case(1604)
       call fit_area(shift_down())
    case(statistics)
       diagnostic=.not.diagnostic
       if(diagnostic)call count_regions
    case(stretch_x,stretch_y)
       call edit_begin
       associate(r=>board%wiring)
         if(id==stretch_x) then
            k=patch_width(r,board%width)
            if(shift_down()) then
               r%cols=max(board%width,k/2)
            else
               r%cols=min(4096,k*2)
            endif
         else
            if(shift_down()) then
               r%rows=max(14,r%rows/2)
            else
               r%rows=min(4096,r%rows*2)
            endif
         endif
       end associate
       call commit_edit(.false.); call clamp_camera
    case(lab_menu)
       lab_origin=view; call show_screen(patch_menu)
    case(1600)
       call open_settings
    case(works,1900)
       if(recovery) then
          call show_screen(studio_home); call tell('RESTORE OR DISCARD THE AUTOSAVE FIRST'); return
       endif
       call works_index(id==1900)
    case(1901)
       paper_examples=.not.paper_examples
    case(1911:1920)
       call blank_job;call begin_panel
       call print_sample(job%bays(1)%plan,id-1910)
       call setup_board;call changed
       group_no=7;part_no=0;test_pin=1
       call tell(press_tips(id-1910))
    case(1351:1359)
       part_no=id-1350+44;anchor=0;chosen=.false.
    case(1201:1211)
       call blank_job; call begin_panel
       call project_card(job%bays(1)%plan,id-1200)
       if(id==1201)job%bays(1)%plan%wiring%wide=.true.
       call setup_board; call changed
       if(id==1201) call tell('PLACE A SWITCH. CHOOSE OUTPUTS THEN LAMP. WIRE GOLD TO BLUE.')
       if(id==1204.or.id==1208) then
          analysing=.true.; call inspect_pin(1,5)
          if(id==1208) then
             do k=5,7
                call inspect_pin(3,k)
             enddo
          endif
       endif
    case(1301:1308)
       job%resume=id-1300; official=.true.; layer=1
       call start_custom(library,.false.)
    case(1401:1408)
       call blank_job; call begin_panel
       if(paper_series)then
          call press_bay(job%bays(1)%plan,id-1400)
       else
          call works_card(job%bays(1)%plan,id-1400)
       endif
       call setup_board; call changed
    case(togglemode)
       call switch_layer
    case(1101:1144)
       part_no=id-1100; anchor=0; chosen=.false.
    case(1151:1157)
       group_no=id-1150; anchor=0; part_no=palette_ids(1,group_no)
    case(1161:1164)
       channel=id-1160; part_no=-1
    case(1172:1179)
       call tune((id-1170)/2,merge(1,-1,mod(id,2)==1)*merge(10,1,shift_down().and.id>=1174))
    case(spin)
       call tune(1,1)
    case(wire_tool)
       part_no=-1; anchor=0; layer=2
    case(bend_key)
       bend=1-bend
    case(select_chip,del_chip)
       part_no=merge(0,-2,id==select_chip); anchor=0
    case(cycle_layer)
       layer=mod(layer+1,3)
    case(sim_hold)
       halt=.not.halt
    case(sim_step)
       halt=.true.; single=.true.
    case(sim_back)
       call cut_video
       halt=.true.; call back(1); if(allocated(manual)) manual=0
    case(sim_rate)
       lab_speed=mod(lab_speed,5)+1
    case(sim_reset)
       call cut_video
       call begin_tape; halt=.true.; latched=0
    case(probe_key)
       analysing=.not.analysing
       if(analysing.and.test_pin>0) call inspect_pin(test_pin,terminal)
    case(clear_trace)
       probes=0; trace_slot=1
    case(sim_edit)
       live=.false.; anchor=0; latched=0; if(allocated(manual)) manual=0; layer=2
    case(go_back)
       select case(view)
       case(works_menu)
          call show_screen(works_origin)
       case(patch_menu)
          call show_screen(lab_origin)
       case(solver_view)
          call stop_search
          proof_at=0; call show_screen(merge(binder,workbench,job%collection))
       case(library)
          call show_screen(from_list)
       case(studio_home)
          call show_screen(title)
       case(details)
          call close_form(.false.)
       case(designer_help)
          call show_screen(help_return)
       case(workbench,binder)
          if(live) then
             live=.false.; anchor=0; latched=0; if(allocated(manual)) manual=0; layer=2; return
          endif
          if(dirty) then
             call ask(go_back,'DISCARD UNSAVED CHANGES AND GO BACK?')
          else
             call show_screen(studio_home)
          endif
       case(cleared,custom_end,paused)
          call exit_custom
       case default
          call show_screen(studio_home)
       end select
    case(new_bay)
       call show_screen(catalogue)
    case(lesson)
       call new_canvas(16)
    case(open_list,manage,send)
       if(view==studio_home) then
          export_mode=id==send
          k=merge(1,2,id==open_list)
          if(export_mode) k=0
          call library_open(k)
          if(export_mode) call tell('SELECT A TITLE AND PRESS EXPORT')
       else if(view==library) then
          if(load_ok) call request_export(reader,.false.,look)
       else
          call request_export(job,.false.,1)
       endif
    case(send_run)
       if(view==library) then
          if(load_ok) call request_export(reader,.true.,look)
       else
          call request_export(job,.true.,1)
       endif
    case(bring)
       if(.not.recovery) dialog=1
    case(read_info)
       if(view==details) then
          details_message=full_caption(form)
       else if(load_ok) then
          details_message=full_caption(reader%bays(look)%plan%info)
          if(reader%collection) details_message=full_caption(reader%info)//lf//lf//'BAY '//two(look)//lf//details_message
       endif
    case(new_book)
       call blank_job; job%n=0; job%collection=.true.; job%info%name='NEW CAMPAIGN'
       call open_builder
    case(recover_work)
       call read_slot(0,job,err,bak)
       if(err/='') then
          call tell(err); return
       endif
       slot=0; which=1; book_row=1
       if(job%collection) then
          call open_builder
       else
          call begin_panel; call setup_board
       endif
       call changed; call tell('RECOVERED / SAVE TO KEEP A NEW COPY')
    case(discard_recovery)
       call ask(id,'DISCARD THE INTERRUPTED SESSION?')
    case(keep,copy_as)
       ok=save_job(id==copy_as,.false.)
    case(earlier,later)
       call undo(merge(-1,1,id==earlier))
    case(lines_on)
       grid_on=.not.grid_on
       if(writing.and..not.files%blocked.and.len(root)>0) then
          if(make_dir(root)) ok=store_text(join(root,'grid.cfg'),trim(merge('ON ','OFF',grid_on)),.true.)
       endif
    case(wiring_on)
       diagram=.not.diagram
    case(closer,farther)
       call set_zoom(merge(1,-1,id==closer))
    case(scroll_left,scroll_right,scroll_up,scroll_down)
       k=merge(32,1,shift_down().and.patching_mode)
       if(id==scroll_left) panx=panx-4*k
       if(id==scroll_right) panx=panx+4*k
       if(id==scroll_up) pany=pany-2*k
       if(id==scroll_down) pany=pany+2*k
       call clamp_camera
    case(cut_parts)
       call copy_marks
       if(clipboard%n==count(marks(:board%n)))call cut_marks
    case(copy_parts)
       call copy_marks
    case(paste_parts)
       call paste_at(gx,gy)
    case(duplicate_parts)
       call duplicate
    case(trash)
       call cut_marks
    case(meta)
       call fill_form
    case(apply,cancel)
       call close_form(id==apply)
    case(handbook)
       help_return=view; guide_page=1; call show_screen(designer_help)
    case(next_guide,prev_guide)
       guide_page=modulo(guide_page-1+merge(1,-1,id==next_guide),4)+1
    case(by_status)
       verify_filter=mod(verify_filter+1,6); pick=1; look=1; call browse
    case(solve_now)
       if(sheet%plan%wiring%bench) return
       proof_at=0
       if(fault(sheet%plan)/='') search_status=invalid
       call show_screen(solver_view)
    case(901:903)
       if(search_status/=busy) solver_goal=id-900
    case(911:913)
       if(search_status/=busy) solver_budget=id-910
    case(start_solver)
       if(search_status/=busy) call search_start
    case(cancel_solver)
       call stop_search
    case(watch_solver,inspect_run)
       if(search_status==busy) return
       if(id==inspect_run.and..not.allocated(failure%keys)) return
       if(id==watch_solver.and.view==library) then
          if(.not.load_ok) return
          call read_selected; which=look; call set_active
       endif
       if(id==watch_solver.and..not.allocated(sheet%computer%keys)) return
       proof_at=0; play_return=view; testing=view/=library; from_here=.false.
       call restart_custom
       watch_return=play_return
       if(id==inspect_run) then
          call watch_route(failure,failed_computer,.true.)
       else
          call watch_route(sheet%computer,.true.)
       endif
    case(save_cpu)
       if(search_status/=busy.and.allocated(sheet%computer%keys)) then
          transfer_data=computer_export(sheet); extension='.p66run'; dialog=2
       endif
    case(skip_bay)
       if(view/=paused.or..not.custom.or..not.job%collection.or.testing) return
       skipped=.true.; job%resume=mod(which,job%n)+1
       call bank_progress(ok)
       if(ok) call tell('BAY SKIPPED / NO SCORE OR TUBE AWARDED')
       call custom_next
    case(sort_list,filter_list)
       if(id==sort_list) then
          alphabetical=.not.alphabetical
          if(writing.and..not.files%blocked.and.len(root)>0) then
             if(make_dir(root)) ok=store_text(join(root,'sort.cfg'),merge('NAME','SLOT',alphabetical),.true.)
          endif
       else
          filter=mod(filter+1,3)
       endif
       pick=1; look=1; call browse
    case(prev_bay,next_bay)
       if(load_ok) look=modulo(look-1+merge(1,-1,id==next_bay),reader%n)+1
    case(delete_it)
       if(selected_file>0) call ask(id,'DELETE THIS CREATION AND ITS PERSONAL BESTS?')
    case(edit_it,open_copy,clone_it,rename_file)
       if(.not.load_ok) return
       call read_selected
       if(id==rename_file) then
          call fill_form; return
       endif
       if(id/=edit_it) then
          slot=0
          do k=1,job%n
             job%bays(k)%personal=input_run(); job%bays(k)%best=0; job%bays(k)%found=0
          enddo
          job%resume=1; call changed
       endif
       if(id==clone_it) then
          ok=save_job(.true.,.false.); dirty=.false.; call browse
       else if(job%collection) then
          call open_builder
       else
          call begin_panel; call setup_board; tool=select_tool
       endif
    case(play_now,run_test,run_here,view_run,view_mine)
       if(view==library) then
          if(.not.load_ok) return
          call read_selected
       endif
       if(job%bays(1)%plan%wiring%bench) then
          if(view==library) then
             call begin_panel; call setup_board
          endif
          if(live) then
             live=.false.; latched=0; if(allocated(manual)) manual=0; layer=2
          else
             call run_panel
             if(performing())editor_sound=0
          endif
          return
       endif
       if(id==view_run.or.id==view_mine) then
          k=merge(look,1,view==library)
          if(id==view_run.and..not.allocated(job%bays(k)%solution%keys).and. &
             .not.allocated(job%bays(k)%computer%keys)) goto 70
          if(id==view_mine.and..not.allocated(job%bays(k)%personal%keys)) goto 70
          proof_at=0; play_return=view; which=k; testing=view/=library; from_here=.false.
          call restart_custom
          watch_return=play_return
          if(id==view_run) then
             if(allocated(sheet%solution%keys)) then
                call watch_route(sheet%solution)
             else
                call watch_route(sheet%computer,.true.)
             endif
          endif
          if(id==view_mine) call watch_route(sheet%personal)
          return
70        call tell('NO RECORDING YET / COMPLETE FROM THE START')
       else
          k=view; call start_custom(k,id==run_here)
       endif
    case(add_bay,move_up,move_down)
       call deck_change(id)
    case(remove_bay)
       if(job%n>0) call ask(id,'REMOVE THIS BAY FROM THE CAMPAIGN?')
    case(continue_run)
       call custom_next
    case(retry)
       call restart_custom
    case(119)
       if(.not.board%wiring%wide)then
          call edit_begin;board%wiring%wide=.true.;call commit_edit(.true.)
          call tell('EXPANDED BAY / FLAG NEEDS STEEL OR TAPE UNDER IT')
       endif
       tool=flag_part
    case(100:118)
       tool=id-100
    case(1801:1804)
       call blank_job;call begin_panel
       call tour(job%bays(1),id-1800)
       call setup_board;call changed
       patching_mode=id>=1803
       if(id==1801)call go_xy(9,-10)
       if(id==1802)call go_xy(-76,12)
       if(id>=1803)call go_xy(-1000000,8)
       if(id==1803)call tell('RUN AND CLICK THE SWITCH. MAP / EAST 1 SHOWS THE COUNTER.')
    case(200:215)
       call new_canvas(id-200)
    case(300:363)
       call choose_row(id-299)
    case(401:412)
       book_row=id-400
    case(502:515)
       call adjust((id-500)/2,merge(-1,1,mod(id,2)==0))
    case(601:604)
       edit_field=id-600; fresh_text=.true.
    case(611:615)
       form%rating=id-610
    case(701:706)
       cursor=id-700; hit(enter)=.true.
    case(801:812)
       sel=id-800; hit(enter)=.true.
    case(820)
       hit(esc)=.true.
    case(821)
       hit(enter)=.true.
    end select
  end subroutine
  logical function inside(x,y,w,h)
    integer x,y,w,h
    inside=mx>=x+dock_x.and.mx<x+w+dock_x.and.my>=y+dock_y.and.my<y+h+dock_y
  end function
  subroutine region(id,x,y,w,h)
    integer id,x,y,w,h
    nports=nports+1
    ports(:,nports)=[id,x+dock_x,y+dock_y,w,h]
    if(port_view/=view) then
       port_view=view; focus=0
    endif
  end subroutine
  subroutine point_mouse(x,y,button,edge,clicks)
    integer x,y,button,edge,clicks,i,id
    if(dialog/=0) return
    mx=x; my=y; key_mode=.false.
    if(edge<0.and.drag_slider/=0)then
       if(mix_visible.or.view==smf_view)call slider_mouse(drag_slider)
       if(view==studio_mix.and.mix_visible)call commit_edit(.true.)
       drag_slider=0;return
    endif
    if(paper_open)then
       call paper_pointer(button,edge);return
    endif
    if(view==running.and.edge==1.and.button==1.and..not.watching.and.replay==0.and.dead==0.and.won==0.and.&
       allocated(freight%bin).and.x>=439.and.y<=25.and..not.settings_open)then
       call open_stock;return
    endif
    if(settings_open) then
       if(lab_open)then
          if(button==1.and.edge==1.and.inside(lab_x,lab_y,lab_w,lab_h))lab_drag=.true.
          if(edge==-1)lab_drag=.false.
          if(lab_drag)then
             lab_compare=.false.;lab_split=max(2,min(98,100*(x-lab_x)/lab_w));return
          endif
       endif
       if(edge/=1.or.button/=1)return
       do i=nports,1,-1
          if(.not.inside(ports(2,i),ports(3,i),ports(4,i),ports(5,i)))cycle
          call settings_action(ports(1,i)); return
       enddo
       return
    endif
    if(atlas_open.and.view==workbench.and.question==0)then
       if(edge/=1.or.button/=1)return
       do i=nports,1,-1
          if(.not.inside(ports(2,i),ports(3,i),ports(4,i),ports(5,i)))cycle
          id=ports(1,i)
          if(id>=1700.or.id==0)call map_action(id)
          return
       enddo
       if(inside(15,55,sw-194,sh-158))call jump_map(x,y)
       return
    endif
    ! The press may have just closed the map over the editing canvas.
    ! Only an active drag owns a release in the underlying workspace.
    if(edge<0.and.drag==0.and.view==workbench)then
       latched=0;return
    endif
    if(edge==0.and.view==title.and.x>=20.and.x<297.and.y>=172.and.y<268) cursor=(y-172)/16+1
    if(view==workbench.and.patching_mode.and.question==0.and..not.export_alert) then
       pointing=on_sheet()
       if(pointing) then
          gx=panx+(mx-canvas_x)/zoom; gy=pany+(my-canvas_y)/zoom
          if(edge==1) call patch_press(button,shift_down())
          if(drag==7.or.drag==8) call patch_move(gx-ax,gy-ay)
       endif
       if(drag==5) call stroke_move
       if(edge<0) then
          latched=0
          if(drag/=0) call patch_end
          return
       endif
       if(pointing.or.drag/=0) return
    endif
    if(edge<0) then
       ! A coalesced pointer stream can end with no final motion event.
       if(drag/=0.and.view==workbench) then
         if(on_sheet()) then
          gx=panx+(mx-canvas_x)/zoom; gy=pany+(my-canvas_y)/zoom
          if(drag/=5) call stroke_move
         endif
       endif
       if(drag>=6) call patch_end
       if(drag/=0) call stroke_end
       return
    endif
    if(view==workbench.and.question==0.and..not.export_alert) then
       pointing=on_sheet()
       if(pointing) then
          gx=panx+(mx-canvas_x)/zoom; gy=pany+(my-canvas_y)/zoom
          if(edge==1) call stroke_start(button,shift_down(),clicks>=2)
       endif
       if(drag/=0.and.(pointing.or.drag==5)) call stroke_move
       if(pointing.or.drag/=0) return
    endif
    if(drag_slider/=0.and.(mix_visible.or.view==smf_view))then
       call slider_mouse(drag_slider);return
    endif
    if(port_view/=view.or.edge/=1.or.button/=1) return
    do i=nports,1,-1
       if(.not.inside(ports(2,i),ports(3,i),ports(4,i),ports(5,i))) cycle
       id=ports(1,i)
       if(id==2219.or.(id>=2350.and.id<=2354))then
          if(view==studio_mix.and.mix_visible)call edit_begin
          drag_slider=id;call slider_mouse(id);return
       endif
       call action(id)
       return
    enddo
  end subroutine
  subroutine wheel(delta)
    integer delta
    if(settings_open.or.question/=0.or.dialog/=0.or.export_alert.or.delta==0) return
    if(paper_open)then
       call paper_action(merge(44,7,paper_page==2)+merge(0,1,delta>0));return
    endif
    if(atlas_open.or.drag/=0)return
    if(view==workbench)then
       if(on_sheet())then
          gx=panx+(mx-8)/zoom;gy=pany+(my-46)/zoom
          call set_zoom(delta)
          panx=gx-(mx-8)/zoom;pany=gy-(my-46)/zoom;call clamp_camera
       else
          call set_zoom(delta)
       endif
    endif
    if(view==library.or.view==binder) call choose_row(pick-delta)
  end subroutine
  subroutine studio_keys(dx,dy,accept)
    integer dx,dy,i,j
    logical accept,cmd,shift
    cmd=command_down(); shift=shift_down()
    if(hit(esc)) then
       if(view==solver_view.and.search_status==busy) then
          call action(cancel_solver); return
       endif
       call action(go_back); return
    endif
    if(view==details) then
       if(hit(right).and.fresh_text) then
          select case(edit_field)
          case(1)
             text_end=len_trim(form%name)
          case(2)
             text_end=len_trim(form%author)
          case(3)
             text_end=len_trim(form%note)
          case(4)
             text_end=len_trim(form%tags)
          end select
          fresh_text=.false.
       endif
       if(hit(42)) call input_text('',.true.)
       if(hit(43).or.hit(down).or.hit(up)) then
          edit_field=modulo(edit_field-1+merge(-1,1,hit(up).or.shift),4)+1
          fresh_text=.true.
       endif
       if(hit(enter)) call close_form(.true.)
       return
    endif
    if(hit(43).and.nports>0) then
       focus=modulo(focus-1+merge(-1,1,shift),nports)+1; key_mode=.true.; return
    endif
    if(accept.and.focus>0.and.focus<=nports.and.key_mode) then
       i=ports(1,focus); call action(i); return
    endif
    if(cmd.and.hit(ks).and.(view==workbench.or.view==binder)) then
       call action(merge(copy_as,keep,shift)); return
    endif
    select case(view)
    case(workbench)
       if(drag/=0) return
       if(.not.cmd.and.hit(19)) then
          call action(togglemode); return
       endif
       if(patching_mode.and..not.cmd) then
          if(hit(62)) call action(run_test)
          if(hit(kr)) call action(spin)
          if(hit(kw)) call action(wire_tool)
          if(hit(25)) call action(select_chip)
          if(hit(42).or.hit(76)) call patch_edit(trash)
          if(hit(46)) call set_zoom(1)
          if(hit(45)) call set_zoom(-1)
          if(hit(15)) call action(cycle_layer)
          if((dx/=0.or.dy/=0).and..not.hit(kw)) then
             if(shift.and.any(chosen)) then
                call edit_begin; call patch_move(dx,dy)
                if(.not.bad_drop) call commit_edit(.true.)
             endif
             gx=gx+dx; gy=gy+dy; call reveal
             mx=canvas_x+(gx-panx)*zoom+zoom/2; my=canvas_y+(gy-pany)*zoom+zoom/2
             pointing=.true.; key_mode=.true.; focus=0
          endif
          if(accept.and.view==workbench) then
             call patch_press(1,shift)
             if(drag>0) call patch_end
          endif
          return
       endif
       if(cmd) then
          if(hit(kz)) call action(merge(later,earlier,shift))
          if(hit(28)) call action(later)
          if(hit(kx)) call action(cut_parts)
          if(hit(6)) call action(copy_parts)
          if(hit(25)) call action(paste_parts)
          if(hit(kd)) call action(duplicate_parts)
          if(hit(ka)) then
             marks=.false.; marks(:board%n)=.true.; tool=0
             if(patching_mode) then
                chosen=.false.; chosen(:board%wiring%n)=.true.; part_no=0
             endif
          endif
          return
       endif
       if(hit(62)) then
          call action(merge(run_here,run_test,shift)); return
       endif
       if(hit(58)) then
          call action(handbook); return
       endif
       if(hit(42).or.hit(76)) call cut_marks
       if(hit(10)) call action(lines_on)
       if(hit(15)) call action(wiring_on)
       if(hit(46)) call set_zoom(1)
       if(hit(45)) call set_zoom(-1)
       if(hit(25)) tool=0
       if(hit(12)) then
          j=locate(board,gx,gy)
          if(j>0) tool=board%obj(j)%k
       endif
       if(hit(ke)) tool=eraser
       do i=1,10
          if(hit(29+i)) tool=i
       enddo
       if(hit(47).or.hit(48)) tool=modulo(tool-1+merge(1,-1,hit(48)),16)+1
       if(dx/=0.or.dy/=0) then
          if(shift.and.any(marks)) call nudge(dx,dy)
          gx=gx+dx; gy=gy+dy; call reveal
          pointing=.true.; key_mode=.true.; focus=0
       endif
       if(accept) then
          call stroke_start(1,shift,.false.); call stroke_end
       endif
    case(library,binder)
       if(hit(62)) then
          call action(play_now); return
       endif
       if(dy/=0) then
          if(view==binder.and.shift) then
             book_row=max(1,min(job%n,book_row+dy))
          else
             call choose_row(pick+dy)
          endif
       endif
       if(view==library.and.dx/=0) call action(merge(next_bay,prev_bay,dx>0))
       if(accept) call action(merge(play_now,add_bay,view==library))
    case(solver_view)
       if(accept) call action(merge(cancel_solver,start_solver,search_status==busy))
    case(designer_help)
       if(dx/=0.or.accept) call action(merge(prev_guide,next_guide,dx<0))
    case default
       if(nports==0.or.port_view/=view) return
       if(dx/=0.or.dy/=0) then
          j=merge(dx,dy,dx/=0)
          focus=modulo(max(1,focus)-1+j,nports)+1; key_mode=.true.
       endif
       if(accept) then
          i=ports(1,1)
          if(view==studio_home) i=new_bay
          if(view==catalogue) i=200
          call action(i)
       endif
    end select
  end subroutine
end module
