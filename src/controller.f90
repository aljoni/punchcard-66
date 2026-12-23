! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
module controller
  use studio_controls
  implicit none
contains
  subroutine focus_pause
    call cancel_reset
    held=.false.; hit=.false.
    if(drag>=6) call patch_end
    if(drag/=0) call stroke_end
    if(live) then
       halt=.true.; latched=0; if(allocated(manual)) manual=0
    endif
    if(paper_open)then
       call lift_pen;return
    endif
    if(view/=running) return
    if(watching) then
       freeze=.true.; return
    endif
    if(replay>0) call stop_demo
    call show_screen(paused)
  end subroutine
  subroutine change_screen(dest,from)
    integer dest,from
    return_to=from
    call show_screen(dest)
  end subroutine
  subroutine bay_index
    sel=unlocked
    call loadrm(sel)
    call show_screen(index_view)
  end subroutine
  subroutine step_game(input_ns)
    integer(8),optional,intent(in) :: input_ns
    integer dy,dx,dir,jump,swap,n,old
    logical accept
    if(present(input_ns))call sample_reset(input_ns)
    clock60=clock60+1; scene_time=scene_time+1
    notice=max(0,notice-1); sound=editor_sound; editor_sound=0
    toast_ticks=max(0,toast_ticks-1)
    if(hit(69))then
       screens=monitor_bank();fx_trial=screens;call cut_video;call persist_monitors
       call tell('CLASSIC ON ALL SCREENS');goto 90
    endif
    if(dialog/=0) goto 90
    if(paper_open)then
       call paper_keys;goto 90
    endif
    if(lab_open)then
       call visual_keys;goto 90
    endif
    if(hit(60).and..not.preview_mode.and..not.typing)then
       if(.not.settings_open)call open_settings
       if(settings_open)call settings_action(1605)
       goto 90
    endif
    if(settings_open) then
       if(hit(esc)) call settings_action(1602)
       if(hit(enter)) call settings_action(1601)
       if(hit(down).or.hit(43))display_row=mod(display_row,6)+1
       if(hit(up))display_row=modulo(display_row-2,6)+1
       if(hit(left)) call settings_action(1610+display_row)
       if(hit(right)) call settings_action(1620+display_row)
       goto 90
    endif
    if(hit(5).and..not.atlas_open.and..not.export_alert.and.question==0.and..not.typing)then
       if((view==workbench.and.patching_mode.and.drag==0).or.&
          (view==running.and..not.watching.and.replay==0.and.dead==0.and.won==0.and.allocated(freight%bin)))then
          call open_stock;goto 90
       endif
    endif
    if(view==workbench.and.question==0.and..not.export_alert.and.drag==0)then
       if(atlas_open)then
          if(hit(esc))call close_map
          if(hit(42))call map_text('',.true.)
          if(hit(enter))call map_action(submit_key)
          if(live)call run_logic(.true.)
          goto 90
       endif
       if(hit(10).and.command_down())then
          call map_action(atlas);call map_action(goto_key)
          if(live)call run_logic(.true.)
          goto 90
       endif
       if(hit(16).and..not.command_down().and..not.live.or.hit(66))then
          call map_action(atlas)
          if(live)call run_logic(.true.)
          goto 90
       endif
       if(hit(74))then
          call map_action(merge(spawn_key,home_key,shift_down()))
       endif
       if(hit(9).and..not.command_down())call fit_area(shift_down())
       if(hit(9).and.command_down())then
          call map_action(atlas);call map_action(find_key)
          if(live)call run_logic(.true.)
          goto 90
       endif
       if(any(held([224,228,227,231])))then
          panx=panx+merge(4,0,held(right))-merge(4,0,held(left))
          pany=pany+merge(3,0,held(down))-merge(3,0,held(up))
          call clamp_camera
       endif
    endif
    if(hit(59).and..not.typing) then
       call open_settings
       goto 90
    endif
    if(question/=0) then
       if(hit(esc).or.hit(17)) call confirm(.false.)
       if(hit(28)) call confirm(.true.)
       goto 90
    endif
    if(export_alert) then
       if(hit(esc)) call action(cancel)
       if(hit(enter)) call action(proceed_export)
       if(hit(62)) call action(test_instead)
       if(hit(22)) call action(check_instead)
       goto 90
    endif
    if(view==workbench.and.drag==0.and..not.live) call validate_slice
    if(dirty.and.drag==0.and.job%n>0) then
       since_save=since_save+1
       if(since_save>=1800) then
          accept=save_job(.false.,.true.)
          if(accept.and.performing())editor_sound=0
          since_save=0
       endif
    endif
    dy=merge(1,0,hit(down).or.hit(ks))-merge(1,0,hit(up).or.hit(kw))
    dx=merge(1,0,hit(right).or.hit(kd))-merge(1,0,hit(left).or.hit(ka))
    accept=hit(enter).or.hit(space).or.hit(88)
    if(view>=music_hall)then
       call hall_keyboard(dx,dy,accept);goto 90
    endif
    if((view==title.or.(view==workbench.and..not.live.and.drag==0)).and.hit(kh))then
       call action(2000);goto 90
    endif
    if(live.and.view==workbench) then
       call run_logic; goto 90
    endif
    if(view>=studio_home.and.view/=custom_end) then
       call studio_keys(dx,dy,accept)
       if(view==workbench) call lesson_step
       if(view==solver_view) call solve_tick
       goto 90
    endif
    if(custom.and.hit(62).and.testing) then
       call exit_custom; goto 90
    endif
    if(hit(km)) then
       mute=1-mute; notice=64
       call persist(.true.)
       sound=9
    endif
    if(view/=running.and.accept) sound=10
    if(view==title.or.view==paused) then
       n=merge(6,5,view==title)
       cursor=modulo(cursor-1+dy,n)+1
       if(dy/=0) sound=9
    endif
    select case(view)
    case(title)
       if(hit(5).and..not.recovery)then
          call works_index(.true.);goto 90
       endif
       if(hit(15).and..not.recovery) then
          call works_index; goto 90
       endif
       if(hit(esc)) cursor=6
       if(accept) then
          select case(cursor)
          case(1)
             call start(merge(1,unlocked,finished))
          case(2)
             call bay_index
          case(3)
             call library_open(0)
          case(4)
             call show_screen(studio_home)
          case(5)
             call change_screen(guide,title)
          case(6)
             quit=.true.
          end select
       endif
    case(index_view)
       old=sel
       sel=min(unlocked,max(1,sel+dx+dy*4))
       if(old/=sel) then
          call loadrm(sel)
          sound=9
       endif
       if(accept) call start(sel)
       if(hit(esc)) call show_screen(title)
    case(guide)
       if(accept.or.hit(esc)) call show_screen(return_to)
    case(paused)
       if(hit(14).and.custom.and.job%collection.and..not.testing) then
          call action(skip_bay)
       else if(hit(esc)) then
          call show_screen(running)
       else if(accept) then
          select case(cursor)
          case(1)
             call show_screen(running)
          case(2)
             if(custom) then
                call restart_custom
             else
                n=room; call start(n)
             endif
          case(3)
             call change_screen(guide,paused)
          case(4)
             call solution
          case(5)
             if(custom) then
                call exit_custom
             else
                call show_screen(title)
             endif
          end select
       endif
    case(running)
       if(hit(15)) layer=mod(layer+1,3)
       if(watching) then
          if(hit(kh).or.hit(esc)) then
             call leave_film
          else
             if(hit(space)) freeze=.not.freeze
             if(hit(kr)) call rewind_film
             if(dx>0) speed=min(4,max(1,speed*2))
             if(dx<0) speed=speed/2
             if(hit(12)) show_input=.not.show_input
             if(hit(55)) then
                freeze=.true.; step_film=.true.
             endif
             call project_frame(sound)
          endif
          if(.not.watching.and.watch_return/=0) call exit_custom
       else if(replay/=0) then
          if(hit(kh).or.hit(esc)) then
             call stop_demo
          else
             call demo_tick
             sound=noise
             noise=0
          endif
       else if(hit(esc)) then
          call show_screen(paused)
       else if(reset_ready) then
          if(custom) then
             call restart_custom
          else
             n=room; call start(n)
          endif
          sound=10
       else if(hit(kh).and.dead==0) then
          call solution
       else
          dir=merge(1,0,held(right).or.held(kd).or.hit(right).or.hit(kd)) - &
              merge(1,0,held(left).or.held(ka).or.hit(left).or.hit(ka))
          jump=merge(1,0,held(space).or.held(up).or.held(kw).or.hit(space).or.hit(kw).or.hit(up))
          swap=merge(1,0,hit(ke).or.hit(kx))
          n=dir+1+4*jump+8*swap
          if(held(kz).or.hit(kz)) n=15
          if(custom.and.elapsed<max_ticks) captured(elapsed+1:elapsed+1)=alphabet(n+1:n+1)
          call advance(n,sound)
          if(won/=0) then
             if(custom) then
                call complete_custom
             else
                call finish_room
             endif
          endif
       endif
    case(custom_end)
       if(accept.or.hit(esc)) call exit_custom
    case(cleared)
       if(custom) then
          if(accept.and.scene_time>15) then
             call custom_next
          else if(hit(kr)) then
             call restart_custom
          else if(hit(esc)) then
             call exit_custom
          endif
       else if(accept.and.scene_time>15) then
          if(room==nroom) then
             call show_screen(ending)
             sound=12
          else
             n=room+1; call start(n)
          endif
       else if(hit(kr)) then
          n=room; call start(n)
       else if(hit(esc)) then
          call show_screen(title)
       endif
    case(ending)
       if(accept) call bay_index
       if(hit(esc)) call show_screen(title)
    end select
90  hit=.false.
    if(reset_ready.or..not.reset_allowed())call cancel_reset
  end subroutine
  subroutine run_logic(navigating)
    logical,optional :: navigating
    integer j,d,m,s
    if(present(navigating))goto 50
    if(hit(esc).or.hit(62)) then
       call action(sim_edit); return
    endif
    if(hit(km)) then
       mute=1-mute; call persist(.true.)
    endif
    if(hit(19).or.(hit(space).and..not.has_unit)) call action(sim_hold)
    if(hit(55)) call action(sim_step)
    if(reset_ready) call action(sim_reset)
    if(hit(15)) call action(cycle_layer)
    if(hit(12)) call action(probe_key)
    if(hit(kz).or.held(kz)) then
       call action(sim_back); return
    endif
 50 if(halt.and..not.single) return
    lab_frame=lab_frame+1
    if(mod(lab_frame,divs(lab_speed))/=0.and..not.single) return
    d=merge(1,0,held(right).or.held(kd))-merge(1,0,held(left).or.held(ka))
    m=d+1+merge(4,0,held(space).or.held(up).or.hit(space))+merge(8,0,hit(ke))
    if(present(navigating).or.command_down())m=1
    do j=1,merge(1,runs(lab_speed),single)
       if(latched>0) manual(latched)=1
       call advance(m,s); m=iand(m,7)
       ! Filter only the automatic feed on a live musical board. Manual
       ! stock operations and game effects use their own routes.
       if(s>0.and.s==clack.and.allocated(wiring_map%music_head).and..not.reader_fx)s=wiring_map%other_clack
       if(s>0) sound=s
    enddo
    single=.false.
  end subroutine
  subroutine solution
    if(.not.custom) then
       call play_demo
    else if(allocated(sheet%solution%keys).and..not.from_here) then
       call watch_route(sheet%solution)
    else if(allocated(sheet%computer%keys).and..not.from_here) then
       call watch_route(sheet%computer,.true.)
    else if(allocated(sheet%personal%keys).and..not.from_here) then
       call watch_route(sheet%personal)
    else
       call tell('NO RECORDING FOR THIS START')
    endif
  end subroutine
end module
