! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
  integer function fixed_key(j) result(k)
    integer j
    integer,parameter :: keys(15)=[40,41,42,44,43,0,58,74,77,75,78,82,81,80,79],axes(10)=[80,79,82,81,80,79,82,81,76,21]
    k=0
    if(j<=15)k=keys(j)
    if(j>26)k=axes(j-26)
  end function
  subroutine perform(g,i,edge,stamp,src)
    integer g,i,k,src
    logical edge
    integer(8) stamp
    k=defaults(1,first_act(g)+i-1)
    select case(g)
    case(ctx_play)
       if(i==13)k=ke
       if(i==6.and.tuning(14)>0)then
          toggle_back=.not.toggle_back;return
       endif
       call seat_event(src,k,.true.,stamp)
    case(ctx_film)
       hit(k)=.true.
    case(ctx_screen)
       hit(k)=.true.
       if(all(prev_pad([10,11])))then
          hit([75,78])=.false.;hit(kr)=.true.
       endif
    case(ctx_punch)
       if(i==7)then
          panel_mode=.true.;return
       endif
       if(i==5.and.tuning(20)>0)then
          call seat_event(src,k,.true.,stamp)
       else
          hit(k)=.true.
       endif
       if(i<=4.and.held(space).and.tuning(20)>0)hit(space)=.true.
    case(ctx_edit,ctx_bench)
       call desk_input(g,i,k,src,stamp)
    case(ctx_nav)
       call navigate(i,k)
    end select
  end subroutine
  subroutine navigate(i,k)
    integer i,k,id
    if(dialog/=0)return
    if(map_typing.or.paper_field/=0)then
       call open_type(merge(3,2,map_typing));return
    endif
    if(settings_open)then
       if(i==10.and..not.preview_mode)call open_panel
       if(i==11.and..not.preview_mode)call settings_action(1605)
       if(i==7.and..not.preview_mode)call settings_action(1603)
       if(i<=6)hit(k)=.true.
       return
    endif
    if(paper_open)then
       if(i==11)then
          call close_stock;return
       else if(i==12.and.paper_page==2)then
          call paper_action(3);panel_mode=.false.;return
       endif
       if(i==10)then
          if(paper_page==2)then
             panel_mode=.false.
          else
             call paper_action(3)
          endif
          return
       endif
       if(i==7.or.i==8)then
          call paper_action(i);return
       endif
       if(i==6)then
          call paper_action(1);return
       endif
    else if(question==0.and..not.export_alert.and..not.atlas_open)then
       if(i==9.and..not.typing.and.view/=workbench)then
          call open_settings;return
       endif
       select case(view)
       case(title,paused,index_view,guide,ending)
          if(i<=6)hit(k)=.true.
          if(view==title)then
             if(i==8)then
                call action(2000);return
             endif
             if(i==10)hit(15)=.true.
             if(i==11)hit(5)=.true.
             if(i==12)call change_screen(guide,title)
          endif
          if(view==paused.and.i==11)hit(14)=.true.
          if(i==8.or.i==7)hit(km)=.true.
          return
       case(cleared,custom_end)
          if(i==10.and.view==cleared)hit(kr)=.true.
          if(i==5.or.i==6)hit(k)=.true.
          return
       case(workbench)
          if(i==10.or.i==6)then
             panel_mode=.false.;return
          endif
          if(i==7.or.i==8)then
             call action(merge(farther,closer,i==7));return
          endif
       case(library,binder)
          if(i==7.or.i==8)then
             call choose_row(pick+merge(-1,1,i==7));return
          endif
          if(i==10)then
             call action(merge(play_now,add_bay,view==library));return
          endif
          if(i==11.and.view==library)then
             call action(edit_it);return
          endif
       case(details)
          if(i==10)then
             call open_type(1);return
          endif
          if(i==11)then
             call close_form(.true.);return
          endif
       case(designer_help)
          if(i==7.or.i==8)then
             call action(merge(prev_guide,next_guide,i==7));return
          endif
       end select
    endif
    if(i==6)then
       hit(esc)=.true.;return
    endif
    if(nports==0)return
    if(focus<1.or.focus>nports)call restore_port
    if(i<=4.or.i>=13)then
       call travel_focus(i);return
    endif
    if(i/=5.or.focus==0)return
    if(port_view/=view)return
    id=ports(1,focus);port_id=id
    if(paper_open)then
       call paper_action(id)
       if(paper_page==2.and.id==3)panel_mode=.false.
    else if(atlas_open)then
       call map_action(id)
    else
       if(question==0.and..not.export_alert)remembered(view)=id
       if(view==workbench)port_before=id
       call action(id)
       if(id>=601.and.id<=604.and.view==details)call open_type(1)
       if(view==workbench.and.(id>=100.and.id<=119.or.id>=1101.and.id<=1144.or.&
          id>=1351.and.id<=1359.or.any(id==[wire_tool,select_chip,del_chip,togglemode,run_test,sim_edit])))panel_mode=.false.
    endif
  end subroutine
  subroutine restore_port()
    integer id
    if(nports==0)return
    id=port_id
    if(id<0)then
       id=ports(1,1)
       if(view==works_menu)id=1300+job%resume
       if(view==studio_home)id=new_bay
       if(view==catalogue)id=200
       if(view==details)id=601
       if(view==patch_menu)id=1201
       if(view==workbench)id=merge(1150+group_no,101,patching_mode)
       if(paper_open)id=56+mod(bag_no-1,5)
       if(question/=0.or.export_alert)id=cancel
    endif
    focus=max(1,findloc(ports(1,:nports),id,dim=1))
  end subroutine
  subroutine travel_focus(i)
    ! Prefer neighbours with an overlapping edge. Triggers also step
    ! through the exact tab order, including irregular control clusters.
    integer i,j,k,best,dx,dy,dist,penalty,v,side,gap
    if(i>=13)then
       focus=modulo(focus-1+merge(-1,1,i==13),nports)+1
    else
       k=focus;best=huge(1)
       do j=1,nports
          dx=2*(ports(2,j)-ports(2,k))+ports(4,j)-ports(4,k)
          dy=2*(ports(3,j)-ports(3,k))+ports(5,j)-ports(5,k)
          v=merge(dx,dy,i<=2)*merge(1,-1,mod(i,2)==0)
          if(v<=0)cycle
          side=abs(merge(dy,dx,i<=2))
          gap=merge(5,4,i<=2)
          penalty=max(0,side-ports(gap,j)-ports(gap,k))
          dist=v+side+5*penalty
          if(dist>=best)cycle
          best=dist;focus=j
       enddo
    endif
    port_id=ports(1,focus);key_mode=.true.;editor_sound=9
  end subroutine
  subroutine tile_cursor()
    call reveal
    if(analysing.and.live)then
       pany=max(pany,gy-max(1,(172+extra_y-11*(trace_rows-4))/zoom)+1)
    endif
    mx=canvas_x+(gx-panx)*zoom+zoom/2;my=canvas_y+(gy-pany)*zoom+zoom/2
    key_mode=.true.;focus=0;pointing=.true.;cursor_pad=.true.
  end subroutine
  subroutine fine_cursor()
    integer a(2),d(2),j,origin
    real v(2),z
    if(.not.units(current_pad)%neutral.or.context_id()/=old_scene(2))return
    origin=merge(1,3,tuning(11)==1)
    a=units(current_pad)%axis(origin:origin+1)
    z=tuning(2)*32767/100
    if(all(abs(a)<=z))return
    if(any(binding(3:4,first_act(context_id()):first_act(context_id()+1)-1)>=31.and.&
         binding(3:4,first_act(context_id()):first_act(context_id()+1)-1)<=34))return
    if(.not.cursor_pad)call tile_cursor
    v=sign(max(0.,(abs(a)-z)/(32767.-z)),real(a))
    do j=1,2
       if(tuning(8+j)>0)v(j)=-v(j)
    enddo
    fraction=fraction+v*(tuning(7)+tuning(8)*v*v)
    d=int(fraction);fraction=fraction-d
    if(all(d==0))return
    pad_recent=.true.;active_pin=0
    call point_mouse(max(canvas_x,min(canvas_x+cw-1,mx+d(1))),max(canvas_y,min(canvas_y+chh-1,my+d(2))),0,0,0)
  end subroutine
  subroutine end_drag()
    pad_drag=.false.;latched=0
    if(drag/=0)call point_mouse(mx,my,1,-1,1)
    key_mode=.true.
  end subroutine
  subroutine choose_terminal()
    integer j,n,m
    if(.not.patching_mode)return
    j=at_device(gx,gy)
    if(j==0)return
    n=outputs(board%wiring%c(j));m=inputs(board%wiring%c(j))
    if(anchor/=0)then
       active_pin=-1
    else if(n>0)then
       active_pin=1
    else
       active_pin=-1
    endif
    if(n+m==0)active_pin=0
  end subroutine
  subroutine cycle_terminal(delta)
    integer delta,j,n,m,k
    j=at_device(gx,gy)
    if(j==0)return
    n=outputs(board%wiring%c(j));m=inputs(board%wiring%c(j))
    if(.not.live)then
       if(anchor/=0)n=0
       if(anchor==0)m=0
    endif
    if(n+m==0)return
    k=merge(active_pin,n-active_pin,active_pin>0)
    k=modulo(k-1+delta,n+m)+1
    active_pin=merge(k,n-k,k<=n)
  end subroutine
  subroutine desk_input(g,i,k,src,stamp)
    integer g,i,k,src,j,q,dx,dy,dir
    integer(8) stamp
    logical multi
    multi=any(prev_pad.and.pad_for(g,13)).and..not.live
    if(.not.cursor_pad)call tile_cursor
    if(i<=4)then
       dir=merge(1,-1,mod(i,2)==0)
       dx=merge(dir,0,i<=2);dy=merge(0,dir,i<=2)
       gx=gx+dx;gy=gy+dy;call tile_cursor
       active_pin=0
       if(pad_drag)then
          call point_mouse(mx,my,0,0,0)
       else if(live.or.(patching_mode.and.part_no==-1))then
          call choose_terminal
       endif
       return
    endif
    if(i==6.and.pad_drag)then
       if(drag/=0)call restore(before)
       drag=0;pad_drag=.false.;latched=0;return
    endif
    if(pad_drag)return
    if(i==5.and.patching_mode.and.part_no==-1.and.active_pin==0.and.key_mode)call choose_terminal
    if(i==5.or.(i==14.and..not.live))then
       if((live.or.(patching_mode.and.part_no==-1)).and.active_pin/=0)exact_pin=active_pin
       if(live.and.analysing.and.exact_pin/=0)then
          j=at_device(gx,gy)
          if(j>0)call inspect_pin(j,abs(exact_pin)+merge(wiring_map%bank,0,exact_pin>0))
       else
          if(patching_mode)then
             call patch_press(merge(1,3,i==5),multi)
             if(drag==6)drag=0
          else
             call stroke_start(merge(1,3,i==5),multi,.false.)
          endif
          pad_drag=drag/=0.or.latched>0
          if(i==14.and.pad_drag)call end_drag
       endif
       exact_pin=0
       if(patching_mode.and.part_no==-1)call choose_terminal
       return
    endif
    if(i==6.and.anchor/=0)then
       anchor=0;active_pin=0;return
    endif
    select case(i)
    case(7)
       panel_mode=.true.;pointing=.false.
    case(9,10)
       dir=merge(-1,1,i==9)
       if(patching_mode.and.(part_no==-1.or.live).and.active_pin/=0)then
          call cycle_terminal(dir)
       else if(live)then
          call action(merge(probe_key,cycle_layer,i==9))
       else if(patching_mode)then
          q=findloc(palette_ids(:,group_no),part_no,dim=1)
          part_no=palette_ids(1+modulo(max(1,q)-1+dir,count(palette_ids(:,group_no)>0)),group_no)
          anchor=0
       else
          tool=modulo(tool-1+dir,17)+1
       endif
    case(11)
       show_commands=.true.;command_no=1
    case(13)
       if(live)then
          if(tuning(14)>0)then
             toggle_back=.not.toggle_back
          else
             call seat_event(src,k,.true.,stamp)
          endif
       endif
    case(16)
       if(.not.patching_mode)return
       if(.not.live.and.part_no/=-1)call action(wire_tool)
       call choose_terminal
    case default
       if(k==kr.and.live)then
          call seat_event(src,k,.true.,stamp)
       else if(k>0)then
          hit(k)=.true.
       endif
    end select
  end subroutine
  subroutine command_key(k)
    integer k,n,j
    n=merge(size(running_cmd),size(commands),live)
    select case(k)
    case(41,43)
       show_commands=.false.
    case(40)
       show_commands=.false.
       if(live)then
          j=running_cmd(command_no)
       else
          j=commands(command_no)
       endif
       if(j==select_chip.and..not.patching_mode)j=100
       if((j==wire_tool.or.j==spin).and..not.patching_mode)then
          call tell('SWITCH TO LOGIC FIRST');return
       endif
       call action(j)
    case(79,80,81,82)
       command_no=1+modulo(command_no-1+merge(1,-1,k==79.or.k==81)*merge(3,1,k>=81),n)
    end select
  end subroutine
