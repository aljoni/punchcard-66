! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! One powered background room. The foreground keeps its own nets, paper
! journal, rewind allocation and machine registers. No SDL callback is used.
module bandstand
  use studio
  use voices
  use midi_press
  use music_press
  implicit none
  character(*),parameter :: synth_name='SYNTHESISER RACK'
  character(10),parameter :: head_mode(3)=[character(10)::'MANUAL','NEXT','CYCLE']
  integer,parameter :: music_hall=19,studio_mix=20,smf_view=21
  character(12),parameter :: venue_name(5)=[character(12)::'TITLE','CAMPAIGN','LOGIC WORKS','PAPER','WORKBENCH']
  integer,parameter :: house(5)=[1,2,4,3,1]
  integer :: walk_offset=0
  integer :: assignments(5)=house,levels(3)=[67,90,86],venue=1,stage_number=-1,house_choice=0
  integer :: desk_solo=0,desk_mute=0,desk_row=1,show_floor=1,visitor=0,visitor_face=1
  integer :: listen_choice=-1
  integer :: hall_from=title,hall_page=1,warning_key=0,music_section=0,music_chip=0
  integer :: aux_epoch=0,hall_time=0,stamp_epoch=0,keep_slot,keep_clack,keep_words,keep_slots
  logical :: reader_fx=.false.
  logical :: old_flags(4),cue_pause=.false.,seat_in_hall=.false.
  type(layout),save :: score
  type(patch),target,save :: ensemble
  type(gridmap),target,save :: orchestration
  type(inventory),target,save :: folios
  type(paper_tape),target,save :: scratch_log
  type(console_bus),save :: score_bus,live_bus,preview_bus
  integer(8),allocatable,save :: parked(:),future(:),stage_bits(:),stage_next(:)
  integer,allocatable,save :: stage_volts(:),stage_manual(:),stage_fields(:,:),pgv(:),pgm(:),pgf(:,:)
  real :: gains(3)=0,monitor_samples(112)=0,activity(2)=0
  character(64) :: hall_status=''
  type(transcription) :: draft_midi
  type(choices_music) :: import_choices
  integer :: manual_period=5
  logical :: clock_details=.false.
  character(9),parameter :: timing_name(4)=[character(9)::'AUTOMATIC','ECONOMY','PRECISION','MANUAL']
  type(estimate) :: report_midi
  integer :: import_source=title,audition=0,audition_key=1,unpack_error=0
  type(chip) :: audition_chip,voice_edit
  type(console_bus),save :: rehearsal
  type(console_bus),allocatable,save :: cue_bank(:)
  integer(2),allocatable,save :: contact_sheet(:,:)
  integer,allocatable :: mix_racks(:)
  integer :: cue_at(0:49)=-1,at_tick=0,end_tick=0,seek_tick=-1,mark_in=0,mark_out=0,take_only=0
  integer :: studio_page=1,first_strip=1,drag_slider=0
  logical :: rolling=.false.,punch_loop=.false.,mix_visible=.false.
contains
  include 'mix_transport.inc'
  logical function is_midi(path)
    character(*) path
    character(5) last
    integer i,n
    is_midi=.false.;n=len_trim(path)
    if(n<5)return
    last=path(n-4:n)
    do i=1,5
       if(last(i:i)>='a'.and.last(i:i)<='z')last(i:i)=achar(ichar(last(i:i))-32)
    enddo
    is_midi=last(2:)=='.MID'.or.last=='.MIDI'
  end function
  subroutine enter_bus
    old_flags=[memory_error,preview_valid,viewport_valid,interlock]
    keep_words=words_used;keep_slots=rewind_slots;keep_clack=clack
    stamp_epoch=rack_epoch;rack_epoch=aux_epoch
    rack=>ensemble;wiring_map=>orchestration;freight=>folios;journal=>scratch_log
    call move_alloc(bits,parked);call move_alloc(stage_bits,bits)
    call move_alloc(nextbits,future);call move_alloc(stage_next,nextbits)
    call move_alloc(manual,pgm);call move_alloc(stage_manual,manual)
    call move_alloc(volts,pgv);call move_alloc(stage_volts,volts)
    call move_alloc(fields,pgf);call move_alloc(stage_fields,fields)
    memory_error=.false.;hall_bus=.true.
  end subroutine
  subroutine leave_bus
    call move_alloc(bits,stage_bits);call move_alloc(parked,bits)
    call move_alloc(nextbits,stage_next);call move_alloc(future,nextbits)
    call move_alloc(manual,stage_manual);call move_alloc(pgm,manual)
    call move_alloc(volts,stage_volts);call move_alloc(pgv,volts)
    call move_alloc(fields,stage_fields);call move_alloc(pgf,fields)
    rack=>game_rack;wiring_map=>game_map;freight=>game_freight;journal=>game_log
    aux_epoch=rack_epoch;rack_epoch=stamp_epoch
    memory_error=old_flags(1);preview_valid=old_flags(2);viewport_valid=old_flags(3);interlock=old_flags(4)
    words_used=keep_words;rewind_slots=keep_slots;clack=keep_clack;hall_bus=.false.
  end subroutine
  function music_path(which_room) result(path)
    integer which_room
    character(:),allocatable::path
    path=join(root,'hall-'//num(which_room)//'.p66bay')
  end function
  subroutine load_music_settings
    character(:),allocatable::s
    integer i,k(8)
    assignments=house;levels=[67,90,86];reader_fx=.false.
    if(.not.allocated(root))return
    if(len(root)==0)return
    s=load_text(join(root,'music.cfg'),48)
    select case(len(s))
    case(28)
       if(s(:4)/='H17 ')return
    case(29)
       if(s(:4)/='H18 '.or.s(29:29)/='1')return
    case default
       return
    end select
    if(verify(s(5:28),'0123456789')/=0)return
    do i=1,8
       read(s(3*i+2:3*i+4),'(i3)')k(i)
    enddo
    if(any(k(:5)>room_count).or.any(k(6:)>100))return
    assignments=k(:5);levels=k(6:);reader_fx=len(s)==29
  end subroutine
  logical function can_store_music()
    can_store_music=.false.
    if(.not.allocated(root))return
    if(.not.writing.or.len(root)==0.or.files%blocked)return
    can_store_music=make_dir(root)
  end function
  subroutine keep_music
    character(29) s
    write(s,'(a,8i3.3)')'H17 ',assignments,levels
    if(reader_fx)then
       s(:4)='H18 ';s(29:29)='1'
    endif
    if(can_store_music())then
       if(store_text(join(root,'music.cfg'),trim(s),.true.))return
    endif
    hall_status='READ ONLY / SETTINGS LAST THIS SESSION'
  end subroutine
  logical function fits_stage(b)
    type(layout) b
    fits_stage=.false.
    if(b%wiring%n<1.or.b%wiring%n>4096.or.b%wiring%m>16384)return
    if(stock_size(b%wiring)>11000000)return
    if(.not.safe_layout(b))return
    if(count(transport(b%wiring%c(:b%wiring%n)%k))>512)return
    ! Unlimited dispensers could fill a tray without an operator.
    if(any(b%wiring%c(:b%wiring%n)%k>=g_stock.and.b%wiring%c(:b%wiring%n)%k<=g_coil.and.&
          btest(b%wiring%c(:b%wiring%n)%initial,1)))return
    fits_stage=.true.
  end function
  subroutine assign_stage(b)
    type(layout) b
    type(volume) v
    character(:),allocatable::path,raw,prev
    hall_status='CHECK LIMITS OR UNLIMITED SUPPLIES / SEE MUSIC GUIDE'
    if(.not.fits_stage(b))return
    hall_status='CANNOT STORE A MUSIC ROOM / CHECK PERMISSIONS'
    if(.not.can_store_music())return
    v%bays(1)%plan=b
    raw=packed(v,'BAY')
    if(len(raw)==0)return
    path=music_path(venue)
    if(exists(path))then
       prev=load_text(path,max_file)
       if(len(prev)==0)return
       if(.not.store_text(path//'.bak',prev,.true.))return
    endif
    if(.not.store_text(path,raw,.true.))return
    assignments(venue)=0;stage_number=-1
    hall_status='ROOM STORED / ORIGINAL CREATION UNCHANGED'
    call keep_music
  end subroutine
  subroutine start_score(slot_no,choice)
    integer slot_no,choice,m
    type(volume) v
    character(72) why
    logical ok
    ok=.false.
    walk_offset=0;stage_number=slot_no;house_choice=choice;hall_time=0;cue_pause=.false.
    desk_solo=0;desk_mute=0;desk_row=1;show_floor=1;visitor=0
    if(choice==0.and.allocated(root))then
       if(len(root)>0)then
          call unpack(load_text(music_path(slot_no),max_file),v,.false.,why)
          if(why==''.and.v%n==1.and..not.v%collection)then
             if(fits_stage(v%bays(1)%plan))then
                score=v%bays(1)%plan;ok=.true.
             endif
          endif
       endif
       if(.not.ok)hall_status='CANNOT READ PERSONAL ROOM / FACTORY POWERED INSTEAD'
    endif
    m=choice
    if(m<1.or.m>room_count)m=house(slot_no)
    if(.not.ok)call factory_room(score,m)
    call enter_bus
    call mount(score%wiring)
    if(.not.memory_error)call power_on
    if(memory_error)then
       call unplug;hall_status='MEMORY LOW / CHOOSE A SMALLER MACHINE'
    endif
    call leave_bus
  end subroutine
  integer function current_venue()
    current_venue=1
    if(view==music_hall.or.view==studio_mix.or.view==smf_view)then
       current_venue=venue
    else if(view==workbench.or.view==patch_menu.or.view==studio_home)then
       current_venue=5
    else if(any(view==[running,paused,cleared,ending,custom_end,works_menu]))then
       current_venue=2
       if(official.and.custom.or.view==works_menu)current_venue=merge(4,3,paper_series)
    endif
  end function
  logical function performing()
    performing=view==workbench.and.live.and.allocated(wiring_map%instruments)
  end function
  subroutine music_tick(pcm,pending)
    integer(2) pcm(2,block_n),effects(block_n)
    integer pending,i,j,iv,m,volume_index
    real backing(2,block_n),source(2,block_n),solo_preview(2,block_n),sample(2),target(3)
    integer(2) legacy(block_n)
    logical foreground,powered
    call synth(effects,block_n,pending,mute,merge(1,0,view==paused))
    foreground=(view==running.and..not.freeze.and.dead==0.and.rewinding==0).or.&
        (view==workbench.and.live.and..not.halt)
    if(performing().and.live_bus%epoch/=rack_epoch)call empty_bus(live_bus)
    call orchestra(live_bus,source,foreground)
    if(foreground.and.wiring_map%buzzers.and.mute==0)then
       legacy=0;call mix_tones(legacy)
       source=source+spread(legacy/21000.,1,2)
    endif
    iv=current_venue()
    m=assignments(iv)
    if(view==music_hall.and.listen_choice>=0)m=listen_choice
    powered=(levels(1)>0.and.mute==0.or.view==music_hall).and.view/=studio_mix.and.view/=smf_view
    if(view==workbench.and.live.and.(allocated(wiring_map%instruments).or.wiring_map%buzzers))powered=.false.
    if(powered)then
       if(stage_number/=iv.or.house_choice/=m)call start_score(iv,m)
    endif
    powered=powered.and..not.cue_pause.and.ensemble%n>0
    if(view==smf_view)then
       call preview_tick(backing)
       source=0.
    else if(powered)then
       call enter_bus
       call orchestra(score_bus,backing,.true.,desk_solo,desk_mute)
       if(wiring_map%buzzers.and.desk_solo==0)then
          legacy=0;call mix_tones(legacy)
          backing=backing+spread(legacy/21000.,1,2)
       endif
       call clock_board(0)
       hall_time=mod(hall_time,60000000)+1
       call leave_bus
    else
       call orchestra(score_bus,backing,.false.)
       ! Keep the room's release clock advancing off air. Its echo must
       ! never accompany a freshly started performance, even a muted one.
       if(performing())backing=0.
    endif
    preview_bus%v%met=.false.;preview_bus%active=0;preview_bus%over=0
    if(audition>0.and.view==studio_mix)then
       call play_contacts(preview_bus,audition_chip,ibset(0,audition_key-1))
       audition=audition-1
    endif
    call render_bus(preview_bus,solo_preview)
    target=levels*.01
    if(view==smf_view.or.performing())solo_preview=0.
    volume_index=merge(3,1,view==smf_view)
    if(view==paused.or.view==running.and.live_bus%active>0)target(1)=target(1)*.38
    if(mute/=0)target=0
    activity=0
    do i=1,block_n
       gains=gains+max(-.002,min(.002,target-gains))
       sample=backing(:,i)*gains(volume_index)+(source(:,i)+solo_preview(:,i))*gains(3)+effects(i)/21000.*gains(2)
       sample=sample/(1.+abs(sample)*.62)
       sample=max(-.98,min(.98,sample))
       pcm(:,i)=int(31000.*sample,2)
       activity=max(activity,abs(sample))
    enddo
    do i=1,112
       monitor_samples(i)=sum(backing(:,i*7))*.5
    enddo
  end subroutine
end module
