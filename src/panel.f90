! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
module panel
  use glass
  use monitors
  use phosphor
  use pc_storage
  use logic
  implicit none
  include 'paint.inc'
  include 'demo.inc'
  integer,parameter :: title=1,index_view=2,guide=3,running=4,paused=5,cleared=6,ending=7
  integer,parameter :: studio_home=8,workbench=9,library=10,catalogue=11,binder=12,designer_help=13
  integer,parameter :: custom_end=14,details=15,solver_view=16
  logical :: custom=.false.,testing=.false.,previewing=.false.,watching=.false.,freeze=.false.
  logical :: computer_film=.false.,failed_film=.false.,show_input=.false.,step_film=.false.
  integer :: speed=1,scrollx=0,watch_at=0
  integer :: view=title,cursor=1,sel=1,clock60=0,unlocked=1,bests(nroom)=0,bottles(nroom)=0
  integer :: scene_time=0,return_to=title,replay=0,remaining=0,saved(nreg),replay_end=0
  integer :: error_time=0,rewinding=0,notice=0,mute=0,walkmask=0,elapsed=0,death_count=0
  integer :: scrolly=0,fall_tape(0:2,900)=0
  integer :: tape(nreg,900),head=0,available=0
  logical :: finished=.false.,quit=.false.,writing=.true.,failed_save=.false.,personal_best=.false.
  ! Window input only. Never capture this gesture in a replay or rewind slot.
  integer(8),parameter :: reset_delay=750000000_8
  integer(8) :: reset_start=-1
  integer :: reset_percent=0
  logical :: reset_ready=.false.
  type(profile) :: files
  logical,external :: ready,danger
  integer,external :: mix
contains
  ! Adapt only built-in captions at draw time. Original hints, templates
  ! and user metadata stay intact in the machine and its exported records.
  function screen_hint(text) result(out)
    character(*),intent(in) :: text
    character(max(72,len(text))) out
    out=text
    if(.not.fx_mono)return
    select case(text)
    case('WAIT FOR GREEN. CROSS BEFORE THE NEXT PULSE.')
       out='WAIT FOR THE BEAM TO GO OUT. CROSS BEFORE THE NEXT PULSE.'
    case('CLIMB THE GOLD STAIRS. HOLD JUMP. REST ON THE ORANGE FLAGS.',&
         'CLIMB THE GOLD STAIRS. HOLD JUMP. REST ON THE ORANGE FLAGS')
       out='CLIMB THE STAIRS. HOLD JUMP. REST ON THE FLAGS.'
    case('RIDE THE TAPE THROUGH THE RELAY. WALK TO THE GREEN DOOR.')
       out='RIDE THE TAPE THROUGH THE RELAY. WALK TO THE OUT DOOR.'
    case('RIDE THE BLUE SHUTTLE AND LEAP ONTO THE POWERED RAIL.')
       out='RIDE THE SHUTTLE AND LEAP ONTO THE POWERED RAIL.'
    case('TOUCH BOTH PURPLE RELAYS TO CUT THE RED BEAM')
       out='TOUCH BOTH LIGHTNING RELAYS TO CUT THE BEAM'
    case('CIRCUIT LIVE   REACH THE GREEN EXIT')
       out='CIRCUIT LIVE   REACH THE OPEN EXIT'
    case('FIND THE GOLD CARD TO POWER THE STRIPED RAILS')
       out='FIND THE CARD TO POWER THE STRIPED RAILS'
    case('BELTS MOVE YOU AND CORES   PUSH ONTO THE GOLD SOCKET')
       out='BELTS MOVE YOU AND CORES   PUSH ONTO THE SOCKET'
    case('PLACE A SWITCH AND LAMP. WIRE FROM GOLD TO BLUE.')
       out='PLACE A SWITCH AND LAMP. WIRE A SOLID PIN TO A HOLLOW PIN.'
    case('PLACE A SWITCH. CHOOSE OUTPUTS THEN LAMP. WIRE GOLD TO BLUE.')
       out='PLACE A SWITCH. CHOOSE OUTPUTS THEN LAMP. WIRE SOLID TO HOLLOW.'
    case('START FROM A GOLD OUTPUT')
       out='START FROM A SOLID OUTPUT PIN'
    case('CONNECT TO A BLUE INPUT')
       out='CONNECT TO A HOLLOW INPUT PIN'
    end select
  end function
  function two(n) result(out)
    integer :: n
    character(2) out
    write(out,'(i2.2)') min(99,max(n,0))
  end function
  function watch(n) result(out)
    integer :: n
    character(8) out
    out=two(n/3600)//':'//two(mod(n/60,60))//'.'//two(mod(n,60)*100/60)
  end function
  subroutine recover()
    call discover(files)
    call read_profile(files,bests,bottles,mute)
    failed_save=files%blocked
    unlocked=min(nroom,count(bests>0)+1)
    finished=all(bests>0)
    sel=unlocked
  end subroutine
  subroutine persist(preferences)
    logical,optional :: preferences
    if(.not.writing) return
    call write_profile(files,bests,bottles,mute,present(preferences))
    failed_save=files%blocked
  end subroutine
  subroutine cancel_reset
    reset_start=-1; reset_percent=0; reset_ready=.false.
  end subroutine
  subroutine show_screen(id)
    integer :: id
    call cancel_reset
    call cut_video
    view=id; scene_time=0; cursor=1
  end subroutine
  subroutine start(i)
    integer :: i
    custom=.false.; testing=.false.; watching=.false.
    call loadrm(i)
    call show_screen(running)
    error_time=0; head=0; available=0; rewinding=0; replay=0
    elapsed=0; death_count=0
  end subroutine
  subroutine record_frame
    if(rewind_slots==0) return
    head=mod(head,rewind_slots)+1
    tape(:,head)=regs
    if(wide_world)fall_tape(:,head)=falling
    if(rack%n>0) call pack_frame(head)
    available=min(available+1,rewind_slots)
  end subroutine
  subroutine back(count_frames)
    integer :: count_frames,i
    call cut_video
    do i=1,min(count_frames,available)
       regs=tape(:,head)
       if(wide_world)falling=fall_tape(:,head)
       if(rack%n>0) call unpack_frame(head)
       head=modulo(head-2,rewind_slots)+1
       available=available-1
    enddo
    noise=0; error_time=0; rewinding=9
  end subroutine
  subroutine play_demo
    saved=regs
    replay=offset(room); remaining=0; replay_end=0
    call reset
    call show_screen(running)
  end subroutine
  subroutine stop_demo
    call cut_video
    regs=saved
    replay=0; noise=0
  end subroutine
  subroutine demo_tick
    if(replay_end>0) then
       replay_end=replay_end-1
       if(replay_end==0) call stop_demo
       return
    endif
    if(remaining==0) then
       if(replay>=offset(room+1)) error stop 'Invalid solution tape'
       remaining=records(replay)/16
       walkmask=mod(records(replay),16)
       replay=replay+1
    endif
    call cycle(mod(walkmask,4)-1,ibits(walkmask,2,1),ibits(walkmask,3,1))
    remaining=remaining-1
    if(won/=0) replay_end=80
  end subroutine
  subroutine finish_room
    personal_best=bests(room)==0.or.elapsed<bests(room)
    if(personal_best) bests(room)=elapsed
    bottles(room)=max(tube,bottles(room))
    unlocked=max(unlocked,min(room+1,nroom))
    sel=unlocked
    finished=all(bests>0)
    call persist
    call show_screen(cleared)
  end subroutine
end module
