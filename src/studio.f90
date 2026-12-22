! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
module studio
  use navigation
  implicit none
  integer,parameter :: go_back=1,new_bay=2,open_list=3,new_book=4,manage=5,bring=6,send=7, &
      handbook=8,lesson=9,recover_work=10,keep=11,copy_as=12,run_test=13,run_here=14, &
      earlier=15,later=16,lines_on=17,wiring_on=18,meta=19,closer=20,farther=21, &
      cut_parts=22,copy_parts=23,paste_parts=24,duplicate_parts=25,trash=26, &
      play_now=27,edit_it=28,clone_it=29,delete_it=30,sort_list=31,filter_list=32, &
      send_run=33,view_run=34,view_mine=35,add_bay=36,remove_bay=37,move_up=38,move_down=39, &
      apply=40,cancel=41,next_guide=42,prev_guide=43,open_copy=44,rename_file=45, &
      scroll_left=46,scroll_right=47,scroll_up=48,scroll_down=49,discard_recovery=50, &
      continue_run=51,retry=52,close_game=53,prev_bay=54,next_bay=55,read_info=56
  integer,parameter :: solve_now=57,start_solver=58,cancel_solver=59,watch_solver=60,inspect_run=61,save_cpu=62
  integer,parameter :: by_status=63,proceed_export=64,check_instead=65,test_instead=66,skip_bay=67
  logical :: export_alert=.false.,skipped=.false.
  integer :: question=0,edit_field=0,previous=0,dialog=0,home_origin=title,from_list=title
  integer :: book_row=1,look=1,play_return=library,watch_return=0,help_return=studio_home
  integer :: text_end=0
  character(1024) :: details_message=''
  character(56) :: prompt=''
  character(:),allocatable :: transfer_data
  character(12) :: extension=''
  type(caption) :: form
  logical :: typing=.false.,export_mode=.false.,fresh_text=.false.,menu_import=.false.
  logical :: paper_series=.false.,paper_examples=.false.
contains
  function works_file() result(path)
    character(:),allocatable :: path
    path=join(root,merge('paper-works.p66','logic-works.p66',paper_series))
  end function
  subroutine bank_progress(ok)
    logical ok
    ok=.false.
    if(.not.official) then
       ok=save_job(.false.,.false.); return
    endif
    if(writing.and..not.files%blocked.and.len(root)>0) then
       if(make_dir(root)) ok=protected_write(works_file(),packed(job,'LOCAL'),.true.)
    endif
    if(.not.ok) call tell('COULD NOT SAVE CAMPAIGN / CHECK STORAGE')
  end subroutine
  subroutine works_index(press)
    logical,optional :: press
    integer i
    character(72) err
    character(:),allocatable :: path
    paper_series=.false.
    if(present(press))paper_series=press
    if(view/=works_menu) works_origin=view
    call blank_job
    job%n=8; job%collection=.true.; job%info%name='LOGIC WORKS'
    if(paper_series)job%info%name='PAPER PROGRAMMING'
    do i=1,8
       if(paper_series)then
          call press_bay(job%bays(i)%plan,i)
          call press_demo(job%bays(i),i)
       else
          call works_card(job%bays(i)%plan,i)
          call works_demo(job%bays(i),i)
       endif
    enddo
    if(len(root)>0) then
       path=works_file()
       call unpack(load_text(path,max_file),reader,.true.,err)
       if(err/=''.and.exists(path//'.bak')) call unpack(load_text(path//'.bak',max_file),reader,.true.,err)
       if(err==''.and.reader%n==8) then
          job%resume=reader%resume
          do i=1,8
             if(.not.same_game(job%bays(i)%plan,reader%bays(i)%plan)) cycle
             job%bays(i)%best=reader%bays(i)%best
             job%bays(i)%found=reader%bays(i)%found
             job%bays(i)%personal=reader%bays(i)%personal
          enddo
       endif
    endif
    call show_screen(works_menu)
  end subroutine
  subroutine studio_start
    character(:),allocatable :: pref
    call open_shelf
    if(len(root)>0) then
       pref=load_text(join(root,'grid.cfg'))
       grid_on=pref/='OFF'
    endif
    if(recovery) call tell('RECOVERY READY / OPEN DECK DESIGNER')
  end subroutine
  subroutine library_open(filter_by)
    integer filter_by
    if(recovery.and..not.dirty) then
       call show_screen(studio_home); call tell('RESTORE OR DISCARD THE AUTOSAVE FIRST'); return
    endif
    verify_filter=0; filter=filter_by; from_list=view; pick=1; look=1
    call browse
  end subroutine
  subroutine example(b,id)
    type(layout),intent(out) :: b
    integer id,i
    b%info%author='UNIT 06'
    b%style=id+1
    b%info%name='NIGHT MAIL'
    b%info%note='RIDE THE TAPE THROUGH THE RELAY. WALK TO THE GREEN DOOR.'
    do i=0,31
       if(id==3.and.i>7.and.i<23) cycle
       call add_part(b,component(0,merge(4,1,id==1.and.i>=6.and.i<21),i,15))
    enddo
    call add_part(b,component(0,robot,2,14)); call add_part(b,component(0,outlet,29,14))
    call add_part(b,component(0,punch,5,14)); call add_part(b,component(0,bonus,25,14))
    call add_part(b,component(0,16,4,8)); call add_part(b,component(0,16,6,8))
    do i=9,26,4
       call add_part(b,component(0,15,i,6))
    enddo
    select case(id)
    case(1)
       call add_part(b,component(0,switch,12,14)); call add_part(b,component(0,laser,22,7,8))
    case(2)
       b%info%name='PARK AND RIDE'; b%info%rating=2
       b%info%note='PARK THE CORE AND JUMP OVER IT. REACH THE RELAY ABOVE.'
       call add_part(b,component(0,core,7,14)); call add_part(b,component(0,socket,16,14))
       do i=18,22
          call add_part(b,component(0,2,i,12))
       enddo
       call add_part(b,component(0,switch,20,11)); call add_part(b,component(0,laser,24,9,6))
    case(3)
       b%info%name='FERRY SERVICE'; b%info%rating=3
       b%info%note='RIDE THE BLUE SHUTTLE AND LEAP ONTO THE POWERED RAIL.'
       call add_part(b,component(0,car,7,14,4,1,11,124))
       do i=18,21
          call add_part(b,component(0,2,i,11))
       enddo
       call add_part(b,component(0,switch,19,10)); call add_part(b,component(0,laser,27,9,6))
    end select
  end subroutine
  subroutine blank_job
    integer i
    ! Initialise in place to keep large derived temporaries off the main stack.
    call close_map
    job%collection=.false.; job%n=1; job%resume=1; job%info=caption()
    do i=1,max_bays
       job%bays(i)=page()
    enddo
    slot=0; which=1; sheet=>job%bays(1)
    dirty=.false.; since_save=0; book_row=1
  end subroutine
  subroutine new_canvas(id)
    integer id,i
    call blank_job
    call begin_panel
    call setup_board
    select case(id)
    case(0)
       board%wiring%wide=.true.
    case(1:12)
       call template(board,id)
    case(13:15)
       call example(board,id-12)
    case(16)
       board%info%name='MY FIRST SHIFT'
       do i=0,31
          if(i>=11.and.i<=16) cycle
          call add_part(board,component(0,1,i,15))
       enddo
       call add_part(board,component(0,robot,3,14))
       call add_part(board,component(0,outlet,28,14))
       tutorial=1
    end select
    call save_state(history(0))
    call changed
  end subroutine
  subroutine lesson_step
    integer i
    if(tutorial==0) return
    if(tutorial==4.and.allocated(sheet%solution%keys)) then
       if(.not.dirty) tutorial=0
       return
    endif
    tutorial=1
    do i=11,16
       if(locate(board,i,15)==0) return
    enddo
    tutorial=2
    if(any(board%obj(:board%n)%k==punch)) tutorial=3
  end subroutine
  subroutine set_active
    sheet=>job%bays(which)
  end subroutine
  subroutine restart_custom
    call set_active
    call install_layout(sheet%plan)
    if(memory_error)then
       call tell('LOW MEMORY / SAVE BEFORE RUNNING');return
    endif
    if(from_here) then
       sx=gx*tile+128; sy=(gy+1)*tile
    endif
    call begin_tape;hand_count=0
    if(memory_error)then
       call tell('NO SPACE FOR REWIND / SAVE BEFORE RUNNING');return
    endif
    if(from_here) ground=0
    call show_screen(running)
    custom=.true.; watching=.false.; watch_return=0
  end subroutine
  subroutine start_custom(dest,debug)
    integer dest,i
    logical debug
    character(62) msg
    logical solid
    if(job%n<1) then
       call tell('ADD A BAY FIRST'); return
    endif
    skipped=.false.
    which=1
    if(job%collection) which=merge(job%resume,book_row,dest==library)
    do i=which,job%n
       msg=fault(job%bays(i)%plan)
       if(msg/='') then
          call tell('BAY '//two(i)//' / '//msg); return
       endif
    enddo
    if(sheet%plan%wiring%bench) then
       call run_panel; return
    endif
    if(debug) then
       call install_layout(board)
       if((gy>14.and..not.board%wiring%wide).or.solid(gx*tile+128,(gy+1)*tile,hw,hh,0)) then
          call tell('POINT TO A CLEAR SPACE ABOVE THE CURRENT'); return
       endif
    endif
    testing=dest/=library; from_here=debug; play_return=dest
    toast_ticks=0; proof_at=0
    call restart_custom
  end subroutine
  subroutine exit_custom
    if(watching) call leave_film
    custom=.false.; testing=.false.; from_here=.false.; watch_return=0
    if(official) then
       official=.false.; call show_screen(works_menu)
    else if(play_return==library) then
       call browse
    else
       call show_screen(play_return)
    endif
  end subroutine
  subroutine complete_custom
    type(input_run) r
    logical ok
    personal_best=.false.
    if(.not.from_here.and.elapsed<=max_ticks) then
       r%keys=captured(:elapsed)
       if(hand_count>0)r%events=hand_log(:hand_count)
       if(.not.check_route(sheet%plan,r)) then
          call tell('COULD NOT REPRODUCE RUN / RETRY FROM START')
       else if(testing) then
          if(play_return==workbench) then
             if(sheet%solution%rechecked.or.r%prize>=sheet%solution%prize) sheet%solution=r
             call cancel_checks
             if(tutorial/=0) tutorial=4
             call changed
          endif
       else
          sheet%personal=r
       endif
    else if(elapsed>max_ticks) then
       call tell('OVER TEN MINUTES / RUN TOO LONG TO RECORD')
    endif
    if(.not.testing) then
       personal_best=sheet%best==0.or.elapsed<sheet%best
       if(personal_best) sheet%best=elapsed
       sheet%found=max(sheet%found,tube)
       job%resume=mod(which,job%n)+1
       call bank_progress(ok)
       if(ok) toast_ticks=0
    endif
    call show_screen(cleared)
  end subroutine
  subroutine custom_next
    if(which<job%n) then
       which=which+1; call restart_custom
    else if(job%collection) then
       call show_screen(custom_end); editor_sound=12
    else
       call exit_custom
    endif
  end subroutine
  subroutine open_builder
    book_row=max(1,min(book_row,job%n))
    verify_filter=0; filter=1; call read_index; call preview_file
    call show_screen(binder)
  end subroutine
  subroutine read_selected
    job=reader; which=1; book_row=1; slot=merge(0,selected_file,backup_copy)
    dirty=.false.; call set_active
  end subroutine
  subroutine deck_change(mode)
    integer mode,j
    type(page) tmp
    select case(mode)
    case(add_bay)
       if(.not.load_ok.or.reader%collection.or.reader%bays(1)%plan%wiring%bench) then
          call tell('SAVE A SINGLE BAY FIRST'); return
       endif
       if(job%n>=max_bays) then
          call tell('DECK FULL / LIMIT 12 BAYS'); return
       endif
       job%n=job%n+1; book_row=job%n
       job%bays(book_row)=reader%bays(1)
       job%bays(book_row)%personal=input_run()
       job%bays(book_row)%best=0; job%bays(book_row)%found=0
    case(remove_bay)
       if(job%n==0) return
       do j=book_row,job%n-1
          job%bays(j)=job%bays(j+1)
       enddo
       job%n=job%n-1; book_row=max(1,min(book_row,job%n))
    case(move_up,move_down)
       j=book_row+merge(1,-1,mode==move_down)
       if(j<1.or.j>job%n) return
       tmp=job%bays(book_row); job%bays(book_row)=job%bays(j)
       job%bays(j)=tmp; book_row=j
    end select
    job%resume=1; call changed
  end subroutine
  subroutine fill_form
    previous=view
    if(job%collection) then
       form=job%info
    else
       form=job%bays(1)%plan%info
    endif
    edit_field=1; typing=.true.; fresh_text=.true.
    call show_screen(details)
  end subroutine
  subroutine input_text(s,del)
    character(*) s
    logical del
    if(.not.typing.or..not.printable(s)) return
    select case(edit_field)
    case(1)
       call append(form%name)
    case(2)
       call append(form%author)
    case(3)
       call append(form%note)
    case(4)
       call append(form%tags)
    end select
  contains
    subroutine append(t)
      character(*) t
      integer n
      n=merge(0,text_end,fresh_text)
      fresh_text=.false.
      if(del) then
         do while(n>0)
            if(iand(ichar(t(n:n)),192)/=128) exit
            n=n-1
         enddo
         text_end=max(0,n-1); t=t(:text_end)
      else if(n+len(s)<=len(t)) then
         t=t(:n)//s; text_end=n+len(s)
      else
         call tell('FIELD FULL / SHORTEN YOUR TEXT')
      endif
    end subroutine
  end subroutine
  subroutine close_form(save)
    logical save,ok
    if(save.and.len_trim(form%name)==0) then
       call tell('GIVE THIS CREATION A TITLE'); return
    endif
    if(save) then
       if(job%collection) then
          job%info=form
       else
          if(previous==workbench) call edit_begin
          job%bays(1)%plan%info=form
          if(previous==workbench) call commit_edit(.false.)
       endif
       call changed
       if(previous==library) then
          ok=save_job(.false.,.false.)
          if(.not.ok) return
       endif
    endif
    typing=.false.; edit_field=0
    if(previous==library) then
       dirty=.false.; call browse
    else
       call show_screen(previous)
    endif
  end subroutine
  function full_caption(c) result(s)
    type(caption) c
    character(:),allocatable :: s
    s=trim(c%name)//lf//'Creator  '//trim(c%author)//lf//'Difficulty  '//num(c%rating)//' / 5'//lf//&
      'Tags  '//trim(c%tags)//lf//lf//trim(c%note)
  end function
  subroutine request_export(v,run,idx)
    type(volume) v
    logical run
    integer idx
    transfer_data=export_bytes(v,run,idx)
    if(len(transfer_data)==0) then
       call tell('SAVE A BAY OR FINISH A RECORDED RUN FIRST'); return
    endif
    extension='.p66bay'
    if(v%collection) extension='.p66deck'
    if(run) extension='.p66run'
    if(.not.run.and..not.v%bays(1)%plan%wiring%bench.and.deck_status(v)<=unknown_bay) then
       export_alert=.true.; return
    endif
    dialog=2
  end subroutine
  subroutine choose_path(path)
    character(*) path
    character(:),allocatable :: dest
    integer n
    if(dialog==1) then
       call import_file(path)
       if(view==workbench) then
          call begin_panel; call setup_board
       endif
       if(view==binder) call open_builder
    else if(dialog==2) then
       dest=path; n=len_trim(extension)
       if(index(path,trim(extension),back=.true.)/=len(path)-n+1.or.len(path)<n) dest=path//trim(extension)
       if(exists(dest)) then
          call tell('FILE EXISTS / CHOOSE AN UNUSED NAME TO EXPORT')
       else if(store_text(dest,transfer_data,.false.)) then
          call tell('EXPORTED '//trim(extension)//' / READY TO SHARE')
       else
          call tell('EXPORT FAILED / CHOOSE A WRITABLE FOLDER')
       endif
    endif
    dialog=0
  end subroutine
end module
