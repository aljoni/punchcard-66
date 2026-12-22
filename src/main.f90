! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
program punchcard
  use iso_c_binding
  use sdl3
  use social_preview, only: print_cover
  use display
  use desktop_input
  use operator_station
  implicit none
  type(c_ptr) :: window,renderer,texture,stream
  type(audio_spec),target :: spec
  integer :: tw=0,th=0,last_mode=-1,old_w=1024,old_h=576,point_w=1024,point_h=576
  integer(c_int64_t) :: deadline=0
  type(c_ptr) :: upload_ptr
  integer(c_int64_t),target :: event(16)
  integer(c_int32_t) :: words(32)
  integer(c_int64_t),parameter :: step=16666667_c_int64_t
  integer(c_int64_t) :: due,now,started,meter
  integer(c_int16_t),target :: samples(2,block_n)
  logical(c_bool) :: ok,full
  logical :: smoke,desk_smoke,read_fx
  type(monitor_card) :: chosen_screen
  integer :: shown_w=0,shown_h=0,prev_view=-1,last_camera(2)=0,old_tick=0,old_zoom=0,prev_room=0
  logical :: was_live=.false.,was_atlas=.false.,was_movie=.false.
  integer :: key,pending,frames,queued,packets,steps
  character(40) :: arg

  call get_command_argument(1,arg)
  if(arg=="--social-preview") then
     call print_cover
     stop
  endif
  call configure_budget
  if(arg=='--version') then
     include 'version.inc'
     stop
  endif
  desk_smoke=arg=='--designer-smoke'.or.arg=='--logic-smoke'
  smoke=desk_smoke.or.arg=='--music-smoke'.or.arg=='--smoke'.or.arg=='--smoke-portable'.or.arg=='--phosphor-smoke'
  if(arg=='--smoke-portable'.or.arg=='--check-upgrade') then
     call discover(files)
     if(.not.files%portable) error stop 'Missing portable flag'
     call read_profile(files,bests,bottles,mute)
     if(files%blocked) error stop 'Portable data unavailable'
     print '(a)', 'PASS portable path'
     if(arg=='--check-upgrade') then
        if(any(bests<=0).or.any(bottles/=1).or.mute/=1) error stop 'old synthetic profile'
        call studio_start
        call read_index
        call preview_file
        if(.not.load_ok) error stop 'missing custom bay'
        if(verification(reader%bays(1))/=creator_bay) error stop 'custom creator proof'
        if(exists(join(root,'old.p66run'))) call check_legacy
        if(exists(join(root,'facilities.p66deck')))call check_facility
        if(exists(join(files%config,'phosphor.cfg')))then
           if(.not.unpack_screens(load_text(join(files%config,'phosphor.cfg'),card_bytes),screens)) &
                error stop 'legacy monitor profiles'
           if(pack_screens(screens)/=load_text(join(files%config,'phosphor.cfg'),card_bytes))error stop 'profile parity'
           print '(a)','PASS v1.4.0 monitor profile parity'
        endif
        print '(a)','PASS upgrade, all campaign records, sound setting and custom bay'
        stop
     endif
  endif
  writing=.not.smoke
  if(writing) call recover
  if(writing) call studio_start
  if(writing) call load_music_settings
  call loadrm(1)
  call check(SDL_Init(32),'video')
  window=SDL_CreateWindow("PUNCHCARD '66"//c_null_char,1024,576,8224_c_int64_t)
  call check(logical(c_associated(window),kind=c_bool),'window')
  ok=SDL_SetWindowMinimumSize(window,512,288)
  renderer=SDL_CreateRenderer(window,c_null_ptr)
  call check(logical(c_associated(renderer),kind=c_bool),'renderer')
  texture=c_null_ptr
  call monitor
  if(writing.and.allocated(files%config)) then
     if(len(files%config)>0)call decode_screen(load_text(join(files%config,'display.cfg'),32))
     if(len(files%config)>0)read_fx=unpack_screens(load_text(join(files%config,'phosphor.cfg'),card_bytes),screens)
     if(.not.change_window())call safe_window
  endif
  call update_display
  if(.not.smoke)call station_start
  stream=c_null_ptr
  if(SDL_InitSubSystem(16)) then
     spec=audio_spec(int(z'8010'),2,48000)
     stream=SDL_OpenAudioDeviceStream(-1,c_loc(spec),c_null_funptr,c_null_ptr)
     if(c_associated(stream)) then
        if(.not.SDL_ResumeAudioStreamDevice(stream)) then
           call SDL_DestroyAudioStream(stream)
           stream=c_null_ptr
        endif
     endif
  endif
  if(.not.c_associated(stream)) print '(a)','Audio output unavailable. Playing silently.'
  full=.false.; pending=0; frames=0; packets=0; steps=0
  started=SDL_GetTicksNS(); due=started
  do while(.not.quit)
     now=SDL_GetTicksNS()
     if(now<due) call SDL_DelayPrecise(due-now)
     do while(SDL_PollEvent(c_loc(event)))
        words=transfer(event,words)
        select case(words(1))
        case(256,close_request)
           call request_close
        case(1541,1542,1619:1621)
           if(.not.smoke)call pad_event(words(1),words(5),0)
        case(1617)
           if(.not.smoke)call pad_event(words(1),words(5),iand(words(6),255))
        case(focus_lost-1)
           input_blur=.false.
        case(1024:1027)
           call mouse_event(renderer,event)
        case(771)
           call receive_text(event(4))
        case(4096)
           if(.not.settings_open) call receive_drop(event(6))
        case(file_event)
           call dialog_event(event)
        case(focus_lost)
           lab_drag=.false.;call cut_video
           if(.not.smoke)then
              input_blur=.true.;call lose_operator
           endif
        case(key_down,key_up)
           key=words(7)
           if(key<1.or.key>511) cycle
           ! SDL keyboard timestamps and GetTicksNS share the monotonic clock.
           meter=event(2)
           if(meter<=0)meter=SDL_GetTicksNS()
           call physical_key(key,words(1)==key_down,ibits(words(10),8,8)/=0,meter)
           if(words(1)==key_down) then
              ! Snapshot modifiers on the event even for a very short chord.
              if(iand(words(9),int(z'0CC0'))/=0) hit(224)=.true.
              if(iand(words(9),3)/=0) hit(225)=.true.
           endif
        end select
     enddo
     if(((hit(fkey).and.view/=workbench.and..not.typing).or.hit(68)).and.&
          .not.settings_open.and.question==0.and..not.export_alert.and..not.paper_open) then
        call open_settings
        if(settings_open) then
           proposal(1)=merge(2,1,config(1)==1)
           screen_request=1
        endif
     endif
     now=SDL_GetTicksNS()
     due=max(due,now-4*step)
     do while(due<=now)
        if(arg=='--music-smoke')then
           call exercise_music
        else if(arg=='--phosphor-smoke')then
           call exercise_monitors
        else if(desk_smoke) then
           call exercise_desk
        else if(smoke) then
           call exercise
        endif
        meter=SDL_GetTicksNS()
        if(smoke.and..not.desk_smoke)then
           call step_game(steps*step)
        else
           if(smoke)then
              call step_game(now)
           else
              call station_tick(now)
           endif
        endif
        sample_tick=int(min(99999999_8,(SDL_GetTicksNS()-meter)/1000))
        ! Exactly one 48 kHz stereo packet per logical tick. Even without
        ! an audio device, visiting the hall advances the very same clock.
        call music_tick(samples,sound)
        if(c_associated(stream))then
           queued=SDL_GetAudioStreamQueued(stream)
           if(queued>=0.and.queued<12800)then
              ok=SDL_PutAudioStreamData(stream,c_loc(samples),3200)
              if(ok)packets=packets+1
           endif
        endif
        due=due+step
        steps=steps+1
     enddo
     call dialog_tick(window)
     call update_display
     meter=SDL_GetTicksNS()
     call paint_station
     if(fx_active)then
        call monitor_frame
     else
        call magnify
     endif
     sample_render=int(min(99999999_8,(SDL_GetTicksNS()-meter)/1000))
     upload_ptr=c_loc(pic(0,0))
     if(allocated(expanded))upload_ptr=c_loc(expanded(0,0))
     if(fx_active)upload_ptr=c_loc(fx_pixels(0,0))
     call check(SDL_UpdateTexture(texture,c_null_ptr,upload_ptr,tw*4),'upload')
     call check(SDL_RenderClear(renderer),'clear')
     call check(SDL_RenderTexture(renderer,texture,c_null_ptr,c_null_ptr),'copy')
     call check(SDL_RenderPresent(renderer),'present')
     frames=frames+1
  enddo
  if(smoke) then
     print '(a,i0,a,i0,a,f6.2,a,i0)', 'frames ',frames,'  ticks ',steps,'  fps ', &
          frames*1.d9/(SDL_GetTicksNS()-started),'  audio packets ',packets
  endif
  if(c_associated(stream)) call SDL_DestroyAudioStream(stream)
  call SDL_DestroyTexture(texture)
  call SDL_DestroyRenderer(renderer)
  call SDL_DestroyWindow(window)
  call fx_release
  if(.not.smoke)call station_end
  call SDL_Quit()
contains
  subroutine monitor
    type(screen_mode),pointer :: m
    type(c_ptr) p
    p=desktop(display_for(window))
    if(.not.c_associated(p))return
    call c_f_pointer(p,m)
    point_w=max(512,m%w); point_h=max(288,m%h)
    desktop_w=nint(point_w*max(1.,m%density)); desktop_h=nint(point_h*max(1.,m%density))
  end subroutine
  logical function change_window() result(success)
    type(screen_mode),target :: requested
    integer w,h
    success=.false.
    call monitor
    call dimensions(config(2),w,h)
    if(.not.SDL_SetWindowFullscreen(window,.false._c_bool))return
    if(config(1)==3) then
       if(.not.closest(display_for(window),w,h,0.0_c_float,.true._c_bool,requested))return
       if(.not.set_mode(window,c_loc(requested)))return
    else
       if(.not.set_mode(window,c_null_ptr))return
    endif
    if(config(1)==1) then
       if(config(2)>=6.or.w>point_w.or.h>point_h-48) then
          w=16*max(32,min(point_w/18,(point_h-64)/9))
          h=9*(w/16)
       endif
       success=SDL_SetWindowSize(window,w,h)
    else
       success=SDL_SetWindowFullscreen(window,.true._c_bool)
    endif
  end function
  subroutine safe_window
    config=default_screen
    if(.not.change_window())then
       ok=SDL_SetWindowFullscreen(window,.false._c_bool)
       ok=SDL_SetWindowSize(window,768,432)
    endif
    call tell('DISPLAY UNAVAILABLE / USING CLASSIC')
  end subroutine
  subroutine revert_window
    config=old_config
    if(.not.change_window())then
       call safe_window
    else if(config(1)==1) then
       ok=SDL_SetWindowSize(window,old_w,old_h)
    endif
    preview_mode=.false.; settings_open=.true.; proposal=config; nports=0
    display_note='PREVIOUS DISPLAY RESTORED. TRY ANOTHER MODE OR SIZE.'
  end subroutine
  subroutine monitor_frame
    ! Scene cuts and jumps are discontinuities, independent of elapsed time.
    integer camera(2)
    camera=0
    if(view==running)camera=[scrollx,scrolly]
    if(view==workbench)camera=[panx,pany]
    if(prev_view/=view.or.ticks<old_tick.or.prev_room/=room.or.(was_live.neqv.live).or.&
       (was_atlas.neqv.atlas_open).or.(was_movie.neqv.(watching.or.replay>0)).or.&
       any(abs(int(camera,8)-int(last_camera,8))>merge(24,200,view==workbench)).or.zoom/=old_zoom)call cut_video
    last_camera=camera;prev_view=view;old_tick=ticks;prev_room=room;old_zoom=zoom
    was_live=live;was_atlas=atlas_open;was_movie=watching.or.replay>0
    call fx_process(SDL_GetTicksNS())
  end subroutine
  subroutine sample_size(w,h)
    integer w,h,a,b,k(24),q
    real f
    w=rw;h=rh
    if(chosen_screen%slot==1)return
    if(.not.pixels_in(window,a,b))return
    if(min(a,b)<=0)return
    if(config(6)/=3)then
       f=min(real(a)/rw,real(b)/rh)
       if(config(6)==2.and.f>=1)f=aint(f)
       a=nint(rw*f);b=nint(rh*f)
    endif
    k=knobs(chosen_screen)
    q=merge(1280,3840,k(24)==1)
    f=min(1.,real(q)/max(a,b),real(q)*.5625/min(a,b))
    w=max(1,nint(a*f));h=max(1,nint(b*f))
  end subroutine
  subroutine monitor_failed
    call fx_release
    screens=monitor_bank();fx_trial=screens;chosen_screen=monitor_card()
    call tell('LOW VIDEO MEMORY / USING CLASSIC FOR THIS SESSION')
  end subroutine
  subroutine update_display
    integer w,h,mode,it,aw,ah
    logical success,editing
    type(c_ptr) next_texture
    if(preview_mode)then
       remaining_s=int(max(0_8,deadline-SDL_GetTicksNS()+999999999_8)/1000000000_8)
       if(remaining_s==0)screen_request=3
    endif
    if(screen_request/=0)call cut_video
    select case(screen_request)
    case(1)
       ok=points_in(window,old_w,old_h)
       old_config=config; config=proposal; nports=0
       if(change_window())then
          preview_mode=.true.; remaining_s=15
          deadline=SDL_GetTicksNS()+15000000000_8
       else
          call revert_window
          display_note='MODE UNAVAILABLE. TRY WINDOWED OR BORDERLESS.'
       endif
    case(2)
       if(preview_mode.and.writing)then
          success=.false.
          if(allocated(files%config))then
             if(len(files%config)>0)then
                if(make_dir(files%config)) success=store_text(join(files%config,'display.cfg'),encode_screen(),.true.)
             endif
          endif
          if(.not.success)call tell('DISPLAY CHANGED FOR THIS SESSION / CANNOT SAVE')
       endif
       settings_open=.false.; preview_mode=.false.; nports=0
    case(3)
       call revert_window
    end select
    screen_request=0
    do it=1,3
       editing=view==workbench.and.(preview_mode.or..not.settings_open)
       call surface(editing,success)
       chh=168+extra_y
       if(editing.and.live.and.analysing)chh=chh-11*(trace_rows-4)
       if(editing)then
          if(scene_time<=1.and..not.live.and.zoom==12.and.extra_y>=168.and.panx==0.and.pany==2)call fit_sheet
          call clamp_camera
       endif
       chosen_screen=screens%area(area_now())
       if(settings_open)chosen_screen=monitor_card()
       if(lab_open)chosen_screen=fx_trial%area(lab_area)
       call sample_size(aw,ah)
       if(success)then
          call fx_prepare(chosen_screen,aw,ah,lab_open,success)
          if(.not.success)then
             call monitor_failed;cycle
          endif
       endif
       if(success.and.(aw/=tw.or.ah/=th))then
          next_texture=SDL_CreateTexture(renderer,int(z'16362004'),1,aw,ah)
          success=c_associated(next_texture)
          if(success)then
             call check(SDL_SetTextureScaleMode(next_texture,0),'nearest')
             call check(SDL_SetTextureBlendMode(next_texture,0),'opaque')
             if(c_associated(texture))call SDL_DestroyTexture(texture)
             texture=next_texture; tw=aw; th=ah; last_mode=-1
          else if(fx_active)then
             call monitor_failed;cycle
          endif
       endif
       mode=merge(1,2,config(6)==3)
       if(config(6)==2.and.pixels_in(window,w,h))then
          if(w>=rw.and.h>=rh)mode=4
       endif
       if(success.and.(mode/=last_mode.or.rw/=shown_w.or.rh/=shown_h))then
          success=SDL_SetRenderLogicalPresentation(renderer,rw,rh,mode)
          if(success)then
             last_mode=mode;shown_w=rw;shown_h=rh;call cut_video
          endif
       endif
       if(success)return
       if(preview_mode)then
          call revert_window
       else
          call safe_window
       endif
    enddo
    call check(.false._c_bool,'classic display')
  end subroutine
  subroutine check(success,what)
    logical(c_bool) :: success
    character(*) what
    character(kind=c_char),pointer :: message(:)
    integer j
    if(success) return
    call c_f_pointer(SDL_GetError(),message,[1024])
    write(*,'(a)',advance='no') 'SDL '//what//' failed - '
    do j=1,1024
       if(message(j)==c_null_char) exit
       write(*,'(a)',advance='no') message(j)
    enddo
    error stop 1
  end subroutine
  subroutine check_facility
    character(80) err
    integer i
    character(:),allocatable :: input
    input=load_text(join(root,'facilities.p66deck'),max_file)
    call unpack(input,reader,.false.,err)
    if(err/=''.or.reader%n/=2)error stop 'v1.3.0 extended deck'
    if(packed(reader,'DECK')/=input)error stop 'v1.3.0 round trip'
    do i=1,2
       if(.not.check_route(reader%bays(i)%plan,reader%bays(i)%computer))error stop 'v1.3.0 replay'
    enddo
    call decode_screen(load_text(join(files%config,'display.cfg'),32))
    if(any(config/=[1,3,2,3,2,1]))error stop 'v1.3.0 screen'
    print '(a)','PASS v1.3.0 display preferences, extended deck and recordings'
  end subroutine
  subroutine check_legacy
    character(80) err
    logical bak
    call read_slot(2,reader,err,bak)
    if(err/=''.or.reader%n/=2.or..not.reader%collection.or.grid_on) error stop 'legacy campaign or grid'
    call unpack(load_text(join(root,'old.p66bay'),max_file),reader,.false.,err)
    if(err/='') error stop 'legacy bay'
    call unpack(load_text(join(root,'old.p66run'),max_file),reader,.false.,err)
    if(err/='') error stop 'legacy recording'
    print '(a)','PASS v1.1.0 saved campaign, bay, replay and grid'
  end subroutine
  subroutine test_output
    integer i,j,l
    integer,parameter :: scenes(3)=[title,running,workbench]
    integer(8) first,ms(3)
    call open_settings; call paint
    call exercise_pointer(renderer,457,134)
    if(proposal(4)/=2)error stop 'settings pointer'
    call exercise_pointer(renderer,378,236)
    call update_display
    if(.not.preview_mode.or.sw/=768)error stop 'preview'
    deadline=0; call update_display
    if(preview_mode.or.any(config/=default_screen))error stop 'revert'
    proposal(4)=3; call settings_action(1601); call update_display
    call settings_action(1601); call update_display
    if(sw/=1024.or.settings_open)error stop 'confirm'
    analysing=.true.; call inspect_pin(1,5)
    do i=1,7
       config(3:4)=i
       do j=1,3
          config(6)=j; config(5)=1+j
          call update_display; call paint
          call exercise_pointer(renderer,437+extra_x,72)
          if(.not.halt)error stop 'scaled pause'
          call exercise_pointer(renderer,437+extra_x,72)
          if(halt)error stop 'scaled resume'
       enddo
       if(i>5)cycle
       config(5)=2
       do j=1,3
          view=scenes(j)
          if(view==running)call start(1)
          if(view==workbench)then
             live=.false.; call action(1208); call run_panel
             do l=1,180
                call run_logic
             enddo
          endif
          call update_display
          call paint; call magnify
          first=SDL_GetTicksNS()
          do l=1,12
             call paint; call magnify
          enddo
          ms(j)=(SDL_GetTicksNS()-first)/12000
       enddo
       print '(a,5(1x,i0))','VIDEO pixels menu_us game_us scope_us',rw,rh,ms
    enddo
    config=default_screen; call update_display
    print '(a)','PASS screen sizes, scaling, timeout and confirm'
  end subroutine
  subroutine exercise_monitors
    ! Real SDL windows and texture changes, with persistence disabled on disk.
    select case(steps)
    case(3)
       hit(60)=.true.
    case(10)
       if(.not.lab_open)error stop 'open display lab'
       call exercise_pointer(renderer,260,42)
    case(17)
       hit(right)=.true.
    case(25)
       if(.not.fx_active.or.fx_trial%area(1)%slot/=3)error stop 'CRT'
       call exercise_pointer(renderer,139,227)
    case(32)
       if(lab_split/=50)error stop 'split'
       call exercise_pointer(renderer,460,269)
    case(40)
       if(settings_open.or..not.fx_active.or.screens%area(2)%slot/=3)error stop 'apply'
       call exercise_pointer(renderer,459,272)
    case(47)
       if(.not.settings_open)error stop 'curved pointer'
       call exercise_pointer(renderer,399,30)
    case(55)
       if(.not.lab_open)error stop 'settings link'
       call exercise_pointer(renderer,466,15)
       call exercise_pointer(renderer,253,14)
    case(61,68,75)
       hit(right)=.true.
    case(82)
       if(fx_trial%area(2)%slot/=6.or.fx_trial%area(1)%slot/=3)error stop 'profile separation'
       hit(enter)=.true.
    case(96)
       call start(8)
    case(117)
       if(chosen_screen%slot/=6)error stop 'game profile'
       call check(SDL_SetWindowSize(window,915,661),'resize CRT')
    case(135)
       call open_settings;proposal(1)=2;screen_request=1
    case(171)
       if(.not.preview_mode)error stop 'borderless transition'
       screen_request=3
    case(206)
       if(preview_mode.or.config(1)/=1)error stop 'borderless revert'
       call settings_action(1602)
    case(220:319)
       if(mod(steps,10)==0)screens%area(2)%slot=2+(steps-220)/10
    case(322)
       hit(69)=.true.
    case(330)
       if(fx_active.or.any(screens%area%slot/=1))error stop 'Classic recovery'
       print '(a)','PASS Display Lab, curved pointer, LCD, borderless revert, profiles and Classic'
       quit=.true.
    end select
  end subroutine
  subroutine exercise_desk
    select case(steps)
    case(8)
       call exercise_pointer(renderer,82,227)
    case(20)
       if(view/=studio_home) error stop 'missing desk'
       call exercise_pointer(renderer,110,78)
    case(35)
       if(view/=catalogue) error stop 'missing templates'
       call exercise_pointer(renderer,379,177)
    case(46)
       if(view/=workbench) error stop 'missing canvas'
       call check(SDL_SetWindowSize(window,512,288),'minimum size')
    case(67)
       call exercise_pointer(renderer,420,180)
    case(80)
       call exercise_pointer(renderer,254,196)
       if(count(marks)/=1) error stop 'minimum size selection'
       call check(SDL_SetWindowSize(window,915,661),'non-integral size')
    case(114)
       call exercise_pointer(renderer,454,229)
    case(130)
       if(.not.testing.or.view/=running) error stop 'letterboxed playtest'
       hit(62)=.true.
    case(148)
       if(view/=workbench.or.count(marks)/=1) error stop 'restore selection'
       call check(SDL_SetWindowSize(window,1024,576),'restore size')
    case(180)
       call exercise_pointer(renderer,418,60)
       if(tool/=1) error stop 'palette selection'
       print '(a)','PASS designer window, pointer, selection and playtest'
       if(arg=='--designer-smoke') then
          quit=.true.; return
       endif
       call check(SDL_SetWindowSize(window,915,661),'logic pointer scale')
       call action(1201)
    case(195)
       call exercise_pointer(renderer,456,54)
    case(201)
       if(group_no/=2) error stop 'logic drawer'
       call exercise_pointer(renderer,465,138)
    case(210)
       if(part_no/=g_not) error stop 'inverter'
       call exercise_pointer(renderer,110,124)
    case(219)
       call exercise_pointer(renderer,189,32)
    case(226)
       call exercise_pointer(renderer,114,124)
    case(232)
       call exercise_pointer(renderer,105,124)
    case(240)
       if(board%wiring%m/=1) error stop 'feedback lead'
       call exercise_pointer(renderer,455,232)
    case(255)
       if(.not.live) error stop 'workbench did not run'
       if(bits(1)/=mod(ticks,2)) error stop 'oscillator'
       call test_output
       print '(a)','PASS scaled Workbench placement, wiring and oscillator'
       call action(sim_edit);call action(1803);call update_display;call paint
       call exercise_pointer(renderer,205,11)
       if(.not.atlas_open)error stop 'address map input'
       call paint;call exercise_pointer(renderer,380,96)
       if(.not.map_typing)error stop 'choose coordinates'
       call map_text('1000000,8',.false.);hit(enter)=.true.;call step_game
       if(atlas_open.or.gx/=1000000.or.gy/=8)error stop 'travel east'
       hit(74)=.true.;call step_game
       if(gx/=0.or.gy/=0)error stop 'home'
       hit(66)=.true.;call step_game;call paint
       call exercise_pointer(renderer,map_u(board%wiring%c(1)%x)+2,map_v(board%wiring%c(1)%y))
       if(atlas_open.or.abs(gx+1000000)>12)error stop 'map snap'
       call action(run_test);call paint
       call exercise_pointer(renderer,205,11)
       if(.not.atlas_open.or..not.live)error stop 'live map'
       call paint;call exercise_pointer(renderer,242,216)
       if(atlas_open.or.gx/=1000000.or.gy/=8)error stop 'east bookmark'
       call paint;call exercise_pointer(renderer,205,11);call paint
       call exercise_pointer(renderer,92,216)
       if(atlas_open.or.gx/=-1000000.or.gy/=8)error stop 'west bookmark'
       print '(a)','PASS scaled map, keyboard return, live bookmarks and distant pointer travel'
       call exercise_paper
       quit=.true.
    end select
  end subroutine
  subroutine exercise_paper
    integer x,y,i
    call action(sim_edit)
    call action(1911);call update_display;call paint
    x=(sw-512)/2;y=(sh-288)/2
    call exercise_pointer(renderer,124,10)
    if(.not.paper_open)error stop 'paper button'
    call paint;call exercise_pointer(renderer,x+62,y+211)
    if(paper_page/=2)error stop 'select paper'
    call paint;call exercise_pointer(renderer,x+453,y+174)
    if(.not.btest(holes(freight%bin(2),1,80),11))error stop 'last column'
    hit(5)=.true.;call step_game
    call action(run_test)
    if(.not.live)error stop 'run reader'
    do i=1,40
       call run_logic
    enddo
    call paint;hit(5)=.true.;call step_game
    call paint;call exercise_pointer(renderer,x+302,y+18)
    if(paper_page/=3)error stop 'pin panel'
    call paint;call exercise_pointer(renderer,x+399,y+93)
    if(.not.analysing.or.probes(1)/=32)error stop 'twelfth output'
    call close_stock;call action(sim_edit)
    call works_index(.true.);call action(1302);call update_display
    call paint;call exercise_pointer(renderer,475,13)
    call paint;call exercise_pointer(renderer,65,211)
    call paint;call exercise_pointer(renderer,58,75)
    call exercise_pointer(renderer,58,93)
    if(holes(freight%bin(target_bin),1,1)/=5)error stop 'physical keypunch'
    call close_stock
    call advance(15,i)
    if(holes(freight%bin(target_bin),1,1)/=0)error stop 'undo punch'
    print '(a)','PASS paper desk, physical punching, column 80, probe 12 and rewind'
  end subroutine
  subroutine exercise_music
    ! Exercise the shipping stereo pipeline and projected window coordinates.
    select case(steps)
    case(8)
       if(stage_number/=1.or.score_bus%starts/=1.or.maxval(abs(samples))==0)error stop 'title audio'
       call paint;call exercise_pointer(renderer,411,14)
    case(12)
       if(view/=music_hall)error stop 'open hall'
       call paint;call exercise_pointer(renderer,149,54)
    case(16)
       if(hall_page/=2)error stop 'rooms'
       call paint;call exercise_pointer(renderer,465,115)
    case(24)
       if(house_choice/=2.or.ensemble%n/=13)error stop 'select Canon'
       call paint;call exercise_pointer(renderer,337,53)
    case(28)
       if(hall_page/=4)error stop 'visit'
       hit(kd)=.true.
    case(36)
       if(visitor/=1)error stop 'walk'
       call paint;call exercise_pointer(renderer,56,54)
    case(60)
       if(hall_page/=1.or.score_bus%active/=1.or.hall_time/=44)error stop 'cello'
       call paint;call exercise_pointer(renderer,220,222)
    case(70)
       if(view/=workbench.or.board%wiring%m/=56)error stop 'edit score'
       call action(run_test)
    case(100)
       if(.not.live.or.live_bus%active/=1.or.maxval(abs(samples))==0)error stop 'live machine'
       print '(a)','PASS Music Hall stereo, title, rooms, Canon, walk, editable performance'
       quit=.true.
    end select
  end subroutine
  subroutine exercise
    select case(steps)
    case(1)
       hit(enter)=.true.
    case(3)
       call key_event(kr,.true.,.false.,steps*step)
    case(25)
       if(reset_percent<=0.or.reset_percent>=100)error stop 'missing hold strip'
       call key_event(kr,.false.,.false.,steps*step)
    case(40)
       if(elapsed/=38.or.reset_percent/=0)error stop 'cancelled restart'
       print '(a)','PASS in-window hold and release'
       call show_screen(title);hit(enter)=.true.
    case(50)
       hit(kh)=.true.
    case(140)
       call check(SDL_SetWindowSize(window,900,625),'resize')
    case(255)
       call check(SDL_SetWindowSize(window,1024,576),'resize back')
    case(332)
       if(replay_end==0.or.tube/=1.or.won/=1) error stop 'Playback failed'
    case(415)
       if(replay/=0.or.tube/=0.or.won/=0) error stop 'Restore failed'
       hit(esc)=.true.
    case(450)
       if(view/=paused) error stop 'Pause failed'
       quit=.true.
    end select
  end subroutine
end program
