! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
program test_designer
  use controller
  use display
  implicit none
  integer checks,i,j,k,l,n,w,idx,prior,base,t,flag
  character(512) arg
  character(72) err
  character(:),allocatable :: path,data,trial,old,profile_dir,first_export
  type(volume) scratch
  type(layout) original
  type(input_run) r
  logical ok,media,bak
  integer snap(nreg),past(nreg,900)
  checks=0
  call get_command_argument(1,arg)
  media=arg=='--capture'
  if(arg=='--receive') then
     call get_command_argument(2,arg)
     call unpack(load_text(trim(arg),max_file),scratch,.false.,err)
     call require(err=='','foreign file')
     call require(allocated(scratch%bays(1)%solution%keys),'foreign recording')
     call require(scratch%bays(1)%solution%prize==1,'foreign route collects tube')
     print *, 'PASS foreign file, route and tube'
     stop
  endif
  call system_clock(t)
  profile_dir='build/designer-'//num(t)
  call at_root(files,profile_dir)
  call studio_start
  writing=.true.
  call loadrm(1)
  call paint
  call tap(704)
  call require(view==studio_home,'mouse menu')
  call image('desk')
  call tap(new_bay); call tap(212)
  call require(board%info%name=='MASTER CLOCK','open template')
  call tap(100)
  call press(20,14,1); call release_mouse
  call image('designer')
  call require(count(marks)==1,'select lift')
  call adjust(4,1); call require(board%obj(findloc(marks,.true.,dim=1))%duration==115,'lift time')
  hit(227)=.true.; call key(kz)
  call require(board%obj(findloc(marks,.true.,dim=1))%duration==110,'undo property')
  call undo(1); call adjust(1,-1); call adjust(3,-1)
  call require(board%obj(findloc(marks,.true.,dim=1))%travel==6,'lift travel')
  call action(meta); call input_text('TEST BAY',.false.); call action(apply)
  call require(board%info%name=='TEST BAY','title metadata')
  call undo(-1); call require(board%info%name=='MASTER CLOCK','undo metadata')
  call undo(1); call require(board%info%name=='TEST BAY','redo metadata')
  call tap(go_back); call tap(cancel); call require(view==workbench,'cancel discard')
  call tap(go_back); call tap(apply); call require(view==studio_home,'confirm discard')
  call tap(new_bay); call tap(200)
  call require(fault(board)/='','draft')
  call action(keep); call require(slot==1,'draft saved')
  call drag_line(1,0,15,31,15)
  call require(board%n==32.and.level_undo==1,'continuous paint')
  call drag_line(eraser,3,15,12,15)
  call require(board%n==22,'continuous erase')
  call undo(-1); call require(board%n==32,'undo stroke')
  call undo(1); call require(board%n==22,'redo stroke')
  call undo(-1)
  tool=picker; call press(0,15,1); call release_mouse
  call require(tool==1,'eyedropper')
  call drag_line(0,2,14,5,15)
  call require(count(marks)==4,'box select')
  call drag_line(0,2,15,2,12)
  call require(count(board%obj(:board%n)%y==12)==4,'move selection')
  call action(cut_parts); call require(board%n==28,'cut')
  gx=2; gy=15; call action(paste_parts); call require(board%n==32,'paste')
  call action(copy_parts); gy=12; call action(paste_parts)
  call require(board%n==36,'copy')
  call action(duplicate_parts); call require(board%n==40,'duplicate')
  call action(trash); call require(board%n==36,'delete')
  call undo(-1); call require(board%n==40,'restore deletion')
  call action(closer); call require(zoom==24,'zoom')
  call action(scroll_right); call action(scroll_down)
  call require(panx>0.and.pany>2,'pan')
  call action(farther); call adjust(6,1)
  call require(board%width==36,'extend bay')
  do i=1,129
     call adjust(5,1)
  enddo
  k=board%style
  do i=1,128
     call undo(-1)
  enddo
  call require(level_undo==0.and.last_undo==128,'undo capacity')
  do i=1,128
     call undo(1)
  enddo
  call require(board%style==k,'redo capacity')
  call action(lines_on); call require(.not.grid_on,'toggle grid')
  call action(wiring_on); call paint; call require(diagram,'link overlay')
  call action(lines_on); call action(wiring_on)
  call action(go_back); call action(apply)
  do i=13,15
     call new_canvas(i)
     call require(fault(board)=='','example structure')
     call paint
  enddo
  call new_canvas(16)
  call step_game
  call require(tutorial==1,'tutorial needs bridge')
  if(media) open(30,file='build/edit.bgr0',access='stream',form='unformatted',status='replace')
  call frames(9)
  call press(11,15,1)
  do i=11,16
     call motion(i,15)
     call frames(3)
  enddo
  call release_mouse; call frames(8)
  call require(tutorial==2,'tutorial needs card')
  call tap(108); call motion(14,14); call frames(5)
  call press(14,14,1); call release_mouse; call frames(9)
  call require(tutorial==3,'tutorial ready')
  call tap(run_test)
  held(right)=.true.
  do while(view==running.and.elapsed<300)
     call step_game
     if(media.and.mod(elapsed,5)==0) call movie
  enddo
  held=.false.
  call require(view==cleared.and.tutorial==4,'verified tutorial')
  call frames(14)
  call tap(continue_run); call frames(8)
  if(media) close(30)
  call require(view==workbench.and.allocated(sheet%solution%keys),'return to editor')
  call drag_line(4,7,15,12,15)
  call require(.not.allocated(sheet%solution%keys),'editing invalidates proof')
  call place(9,24,14); call place(12,9,14); call place(13,20,11)
  call require(fault(board)=='','connected hazard')
  call place(17,9,14)
  call require(fault(board)/='','missing relay')
  call undo(-1)
  gx=21; gy=14; prior=level_undo
  call action(run_here)
  call require(from_here.and.px/tile==21,'arbitrary test start')
  call key(62)
  call require(view==workbench.and.prior==level_undo.and..not.allocated(sheet%solution%keys),'no debug credit')
  call action(meta); call input_text('中央',.false.); call input_text(' ',.false.)
  call input_text('MAIL',.false.); call action(602); call input_text('TEST',.false.)
  call action(603); call input_text('A short test of the transport.',.false.)
  call action(604); call input_text('TAPE',.false.); call action(613); call action(apply)
  call require(board%info%name=='中央 MAIL'.and.board%info%rating==3,'UTF-8 fields')
  call action(run_test)
  call require(view==running.and.testing,'playtest')
  call step_game
  call key_event(kr,.true.,.false.,1000000000_8)
  call step_game(1350000000_8)
  call step_game(1750000000_8)
  call key_event(kr,.false.,.false.,1800000000_8)
  call require(elapsed==0.and.available==0.and.testing,'restart from the real playtest start')
  call play_right
  call require(view==cleared.and.tube==1.and.allocated(sheet%solution%keys),'playtest verification')
  call require(all(bests==0).and.all(bottles==0).and.unlocked==1,'campaign isolation')
  call key(62)
  call require(status_of(sheet)=='CREATOR VERIFIED + TUBE','verified with tube')
  call tap(keep); call require(.not.dirty.and.slot==2,'save')
  ok=store_text('build/slot-01.p66',packed(job,'LOCAL'),.true.)
  call require(ok,'portable installer test creation')
  call require(load_text('build/slot-01.p66',max_file)==load_text('tests/v110/slot-01.p66.txt',max_file), &
       'identical v1.1 creator fixture including rewind')
  first_export=export_bytes(job,.false.,1)
  path=join(profile_dir,'中央 café.p66bay')
  call action(send); call choose_path(path)
  call require(load_text(path,max_file)==first_export,'export with Unicode path')
  ok=store_text('build/interchange.p66bay',first_export,.true.)
  call require(ok,'cross platform exchange fixture')
  call action(copy_as)
  call require(slot==3,'save as')
  call action(meta); call input_text('RECOVER ME',.false.); call action(apply)
  since_save=1799; call step_game
  call require(recovery.and.exists(path_for(0)),'autosave')
  call blank_job; call studio_start; call show_screen(studio_home)
  call action(recover_work)
  call require(board%info%name=='RECOVER ME'.and.slot==0,'recover without replacing')
  call action(keep)
  call require(.not.recovery,'clear recovery')
  call place(15,1,4); call action(keep)
  call require(exists(path_for(slot)//'.bak'),'backup')
  ok=store_text(path_for(slot),'broken',.true.)
  call read_slot(slot,scratch,err,bak)
  call require(bak.and.err=='','backup fallback')
  call action(go_back)
  call at_root(files,profile_dir//'-clean')
  files%portable=.true.; call studio_start
  call action(bring); call choose_path(path)
  call require(load_ok.and.matches==1.and.reader%bays(1)%best==0,'clean import')
  call tap(play_now); call play_right
  call require(view==cleared.and.sheet%best>0.and.sheet%found==1,'custom progress')
  call action(go_back); call paint
  call require(allocated(reader%bays(1)%personal%keys),'load recorded run')
  call action(send_run); call choose_path(join(profile_dir,'record.p66run'))
  data=load_text(join(profile_dir,'record.p66run'),max_file)
  call unpack(data,scratch,.false.,err); call require(err=='','import run')
  call action(view_mine)
  call require(watching,'watch own run')
  call key(space); call require(freeze,'pause')
  call key(space); call key(right); call require(speed==2,'playback speed')
  call key(kr); call require(watch_at<=2,'restart')
  call key(esc); call require(view==library,'leave recording')
  call action(play_now)
  do i=1,50
     call step_game
  enddo
  snap=regs; past=tape; prior=elapsed
  call key(kh)
  do while(watching.and.watch_at<len(film))
     call step_game
  enddo
  call require(won==1.and.tube==1,'watch creator recording')
  call key(kh)
  call require(all(snap==regs).and.all(past==tape).and.elapsed==prior,'restore live run and rewind history')
  call key(esc); call action(go_back)
  call action(clone_it)
  call require(matches==2,'same title separate slots')
  call choose_row(2); call require(reader%bays(1)%best==0,'independent record')
  call action(sort_list); call action(filter_list)
  call require(matches==2.and.alphabetical,'filtered by bay')
  call action(go_back); call action(new_book)
  call action(add_bay); call choose_row(2); call action(add_bay)
  call action(move_up); call require(job%n==2.and.book_row==1,'campaign reorder')
  call action(remove_bay); call action(apply)
  call require(job%n==1,'remove bay')
  call action(add_bay); call action(keep)
  data=export_bytes(job,.false.,1)
  call unpack(data,scratch,.false.,err)
  call require(err==''.and.scratch%n==2.and.scratch%collection,'whole deck')
  call action(go_back); call action(manage)
  call require(matches==1.and.reader%collection,'campaign filter')
  call action(play_now); call play_right; call action(go_back)
  call require(reader%resume==2,'campaign resume saved')
  call action(play_now); call require(which==2,'campaign resumed')
  call play_right; call action(continue_run)
  call require(view==custom_end.and.all(job%bays(:2)%found==1),'deck complete')
  call paint
  call action(go_back); call action(delete_it); call action(cancel)
  call require(matches==1,'cancel delete')
  call action(delete_it); call action(apply)
  call require(matches==0,'delete confirmed')
  call new_canvas(13)
  call new_canvas(0)
  call action(solve_now)
  call require(search_status==invalid,'invalid layout solver')
  call action(go_back)
  call new_canvas(10)
  call action(solve_now); call action(902); call action(start_solver)
  call step_game
  call require(search_status==busy,'incremental search yields')
  call action(cancel_solver)
  call require(search_status==cancelled.and..not.allocated(sheet%computer%keys),'cancel search')
  call action(go_back)
  call new_canvas(13)
  call action(send); call require(export_alert,'friendly unverified warning')
  call action(cancel); call require(.not.export_alert,'cancel export')
  call action(send); call action(proceed_export); call require(dialog==2,'unverified export allowed')
  call choose_path(join(profile_dir,'unverified.p66bay'))
  call unpack(load_text(join(profile_dir,'unverified.p66bay'),max_file),scratch,.false.,err)
  call require(err==''.and.deck_status(scratch)==unknown_bay,'unverified import')
  call action(send); call action(check_instead); call action(902); call action(start_solver)
  do while(search_status==busy)
     call step_game; call paint
  enddo
  call require(search_status==solved.and.verification(sheet)==machine_bay,'machine verified')
  call require(sheet%computer%prize==1.and.sheet%best==0.and..not.allocated(sheet%solution%keys),'no creator credit')
  call image('solver')
  data=computer_export(sheet)
  call unpack(data,scratch,.false.,err)
  call require(err==''.and.deck_status(scratch)==machine_bay,'computer provenance')
  call action(watch_solver)
  call key(left); call require(speed==0.and.computer_film,'computer label / slow motion')
  call key(space); n=watch_at; call key(55); call require(watch_at==n+1.and.freeze,'step one tick')
  call key(esc); call require(view==solver_view,'return to solver')
  call action(go_back)
  call action(meta); call input_text('EDITED TITLE',.false.); call action(apply)
  call require(verification(sheet)==machine_bay,'metadata does not invalidate')
  sheet%best=167; sheet%found=1
  call place(15,8,5); call place(16,9,5)
  call require(verification(sheet)==machine_bay.and.recheck_delay==0,'wall ornaments leave proof intact')
  call require(sheet%best==167.and.sheet%found==1,'ornaments retain records')
  call undo(-1); call undo(-1)
  call require(verification(sheet)==machine_bay.and.sheet%best==167,'cosmetic undo preserves proof and records')
  call place(9,8,5); call require(verification(sheet)==unknown_bay,'moved tube invalidates')
  call frames(9)
  call require(verification(sheet)==replayed_bay.and.sheet%computer%prize==0,'automatic validation revisits tube')
  call action(earlier)
  call require(verification(sheet)==machine_bay.and.sheet%computer%prize==1,'restore proof by undo')
  call place(1,17,14); call frames(10)
  call require(failure_tick>0.and.verification(sheet)==unknown_bay,'failed tape stored')
  call action(solve_now); call action(inspect_run)
  call require(watching.and.failed_film.and.computer_film,'inspect failed replay')
  call key(esc); call action(go_back)
  call undo(-1)
  call action(run_test); call play_right; call key(62)
  call require(verification(sheet)==creator_bay.and.allocated(sheet%computer%keys),'coexisting proofs')
  call place(1,19,9); call frames(9)
  call require(verification(sheet)==replayed_bay.and.sheet%solution%rechecked.and.sheet%computer%rechecked,'both rechecked')
  call place(1,18,9); call place(1,17,14)
  call frames(9)
  call require(verification(sheet)==unknown_bay,'later revision supersedes old replay')
  call undo(-1); call frames(9)
  call require(verification(sheet)==replayed_bay,'recover from failed edit')
  call action(keep); call action(go_back); call action(open_list)
  call action(by_status)
  call require(verify_filter==1.and.matches==0,'verification filter')
  call action(go_back); call action(new_book); call action(add_bay); call action(add_bay)
  call action(keep); call action(go_back); call action(manage)
  call action(play_now); call key(esc); call key(14)
  call require(which==2.and.job%bays(1)%best==0.and.job%bays(1)%found==0,'skip gives no credit')
  call key(esc); call key(14)
  call require(view==custom_end.and.all(job%bays(:2)%best==0),'skip final without completion')
  call action(go_back); call action(go_back)
  call new_canvas(13)
  do i=1,130
     call adjust(5,1)
  enddo
  call new_canvas(13)
  call adjust(6,1); call require(board%width==36,'wide canvas')
  call adjust(6,-1)
  call action(solve_now); call action(902); call action(start_solver)
  do while(search_status==busy)
     call step_game
  enddo
  call action(go_back)
  do i=1,130
     call adjust(5,1)
  enddo
  call undo(-1); call require(verification(sheet)==machine_bay,'proof survives ring wrap')
  call new_canvas(13)
  sheet%solution%keys=repeat('1',600)//repeat('2',167)
  call require(check_route(board,sheet%solution),'delayed fixture')
  call place(1,18,9); call frames(7)
  call require(verification(sheet)==replayed_bay,'multi slice recheck')
  call place(1,20,9); call place(1,18,14)
  call frames(7); call require(verification(sheet)==unknown_bay,'stale checks cancelled')
  call new_canvas(13)
  sheet%solution%keys=repeat('1',600)//repeat('2',167)
  call action(solve_now); call action(903); call action(start_solver)
  do while(search_status==busy)
     call step_game
  enddo
  call require(search_status==solved.and.benchmark_time()<767,'strict improvement')
  call action(go_back)
  call new_canvas(13)
  call adjust(5,1)
  sheet%solution%keys=repeat('1',500)//repeat('F',12)//repeat('2',167)
  call require(check_route(board,sheet%solution),'rewinding creator recording')
  call undo(-1)
  call require(verification(sheet)==creator_bay,'undo visual edit after playtest')
  call place(1,18,9); call frames(9)
  call require(verification(sheet)==replayed_bay.and.sheet%solution%prize==1,'rewind crossing a validation slice')
  call new_canvas(13)
  call drag_line(1,28,2,28,14)
  call require(fault(board)==''.and.verification(sheet)==unknown_bay,'sealed bay remains a valid experiment')
  call action(send); call action(proceed_export)
  call choose_path(join(profile_dir,'sealed.p66bay'))
  call unpack(load_text(join(profile_dir,'sealed.p66bay'),max_file),scratch,.false.,err)
  call require(err==''.and.same_game(board,scratch%bays(1)%plan),'share deliberately blocked exit')
  call action(run_test); call require(view==running,'play with sealed exit')
  call key(62); call action(solve_now); call action(911); call action(901); call action(start_solver)
  do while(search_status==busy)
     call step_game
  enddo
  call require(search_status==limited.and.verification(sheet)==unknown_bay,'limited search leaves unverified')
  call action(go_back)
  call new_canvas(13)
  tool=1; call press(3,11,1)
  call point_mouse(14+7*12,52+(11-2)*12,1,-1,1)
  call require(all([(locate(board,i,11)>0,i=3,7)]),'coalesced drag release')
  call undo(-1)
  call require(locate(board,3,11)==0,'single undo of drag')
  job%collection=.true.; call open_builder
  call action(send); call action(check_instead)
  call require(view==solver_view,'solver from unverified campaign')
  call action(901); call action(start_solver)
  do while(search_status==busy)
     call step_game
  enddo
  call action(go_back)
  call require(view==binder.and.deck_status(job)==machine_bay,'machine proof in campaign')
  files%blocked=.true.; ok=save_job(.false.,.false.)
  call require(.not.ok.and.dirty,'blocked write leaves document open')
  print '(a,i0)','PASS designer checks ',checks
contains
  subroutine require(p,name)
    logical p
    character(*) name
    if(.not.p) then
       print *,name,view,toast
       error stop 'designer regression'
    endif
    checks=checks+1
  end subroutine
  subroutine key(code)
    integer code
    hit(code)=.true.; call step_game
  end subroutine
  subroutine tap(id)
    integer id,port,x,y
    call paint
    port=findloc(ports(1,:nports),id,dim=1)
    call require(port>0,'visible control '//num(id))
    x=ports(2,port)+ports(4,port)/2; y=ports(3,port)+ports(5,port)/2
    call point_mouse(x,y,1,1,1)
    call point_mouse(x,y,1,-1,1)
    call step_game
  end subroutine
  subroutine motion(x,y)
    integer x,y
    call point_mouse(14+x*12,52+(y-2)*12,0,0,0)
  end subroutine
  subroutine press(x,y,button)
    integer x,y,button
    call point_mouse(14+x*12,52+(y-2)*12,button,1,1)
  end subroutine
  subroutine release_mouse
    call point_mouse(mx,my,1,-1,1)
  end subroutine
  subroutine drag_line(tool_id,x,y,u,v)
    integer tool_id,x,y,u,v
    tool=tool_id
    call press(x,y,merge(3,1,tool==eraser))
    call motion(u,v); call release_mouse
  end subroutine
  subroutine place(tool_id,x,y)
    integer tool_id,x,y
    call drag_line(tool_id,x,y,x,y)
  end subroutine
  subroutine play_right
    integer steps
    held(right)=.true.
    do steps=1,420
       held(kz)=steps>50.and.steps<56
       call step_game
       if(view/=running) exit
    enddo
    held=.false.
    call require(view==cleared,'finish using controls')
  end subroutine
  subroutine frames(m)
    integer m,stepno2
    do stepno2=1,m*5
       call step_game
       if(media.and.mod(stepno2,5)==0.and.tutorial>0) call movie
    enddo
  end subroutine
  subroutine movie
    call paint
    write(30) pic
  end subroutine
  subroutine image(name)
    character(*) name
    integer x,y,p
    call paint
    if(.not.media) return
    open(40,file='build/'//name//'.ppm',access='stream',form='unformatted',status='replace')
    write(40) 'P6'//lf//'512 288'//lf//'255'//lf
    do y=0,287
       do x=0,511
          p=pic(x,y)
          write(40) char(ibits(p,16,8))//char(ibits(p,8,8))//char(ibits(p,0,8))
       enddo
    enddo
    close(40)
  end subroutine
end program
