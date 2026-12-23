! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! A socket is a physical junction. Wire crossings between sockets are insulated.
module logic
  use address_space
  use paper_stock
  implicit none
  include 'machine.inc'
  integer,parameter :: chips=131072,leads=524288
  integer :: chip_limit=65536,lead_limit=262144,tape_budget=67108864,rewind_slots=900,words_used=0
  integer :: probes(16)=0,probe_trace(16,900)=0
  ! Only while executing one input of a pre-sweep movie.
  logical :: old_landing=.false.
  logical :: memory_error=.false.,preview_valid=.false.,viewport_valid=.false.
  integer,parameter :: g_and=1,g_or=2,g_not=3,g_nand=4,g_nor=5,g_xor=6,g_xnor=7,g_buf=8, &
       g_toggle=9,g_sr=10,g_d=11,g_delay=12,g_clock=13,g_timer=14,g_pulse=15,g_rise=16,g_fall=17,g_count=18, &
       g_high=19,g_low=20,g_key=21,g_button=22,g_plate=23,g_body=24,g_core=25,g_socket=26,g_tube=27, &
       g_card=28,g_ray=29,g_near=30,g_door=31,g_bridge=32,g_floor=33,g_lift=34,g_belt=35,g_beam=36, &
       g_spike=37,g_lamp=38,g_rgb=39,g_digit=40,g_panel=41,g_tone=42,g_exit=43,g_joint=44,g_voice=53
  character(13),parameter :: device(53)=[character(13)::&
       'AND','OR','NOT','NAND','NOR','XOR','XNOR','BUFFER','TOGGLE','SR LATCH','D FLIP FLOP','DELAY',&
       'CLOCK','TIMER','PULSE','RISING EDGE','FALLING EDGE','COUNTER','HIGH','LOW','SWITCH','BUTTON',&
       'PLATE','UNIT SENSOR','CORE SENSOR','SOCKET SENSOR','TUBE SENSOR','CARD SENSOR','LIGHT CURTAIN',&
       'PROXIMITY','DOOR','BRIDGE','PLATFORM','SHUTTLE DRIVE','TAPE DRIVE','LASER','HOT TILE','LAMP',&
       'COLOUR LAMP','HEX DIGIT','BIT PANEL','BUZZER','OUT LOCK','JUNCTION',&
       'CARD READER','CARD PUNCH','TAPE READER','TAPE PUNCH','STORE','KEYPUNCH','CARD SUPPLY','TAPE SUPPLY','SYNTH RACK']
  character(64),parameter :: legend(53)=[character(64)::&
       'ALL INPUTS HIGH','ANY INPUT HIGH','REVERSES THE SIGNAL / TRY WIRING BACK TO ITSELF',&
       'LOW WHEN ALL INPUTS HIGH','HIGH WHEN ALL INPUTS LOW','ODD NUMBER OF HIGH INPUTS','EVEN NUMBER OF HIGH INPUTS',&
       'COPIES A SIGNAL AFTER ONE TICK','A RISING EDGE FLIPS Q / B RESETS','A SETS / B RESETS AND WINS TIES',&
       'A DATA / B CLOCK UP / C RESET','A HELD BACK BY N TICKS / B CLEARS',&
       'PERIOD AND HIGH TIME IN TICKS / A RESET','A HIGH FOR N TICKS TO TURN ON / B RESET',&
       'A RISE STARTS N HIGH TICKS / B RESET','ONE TICK WHEN A TURNS ON','ONE TICK WHEN A TURNS OFF',&
       'A CLOCK UP / B RESET / BIT 0 AT FIRST OUTPUT','ALWAYS ON','ALWAYS OFF','CLICK IN RUN OR PRESS E BESIDE SWITCH',&
       'HOLD IN RUN OR TAP E BESIDE BUTTON','WEIGHT OF UNIT 06 OR CORE ON THIS TILE',&
       'UNIT 06 OVERLAPS THIS TILE','ANY CORE OVERLAPS THIS TILE','PLACE OVER A SOCKET TO SENSE A PARKED CORE',&
       'TUBE COLLECTED','CARD COLLECTED','DETECTS UNIT OR CORE ALONG ARROW','UNIT WITHIN RANGE IN TILES',&
       'HIGH OPENS / WAITS UNTIL CLEAR TO CLOSE','HIGH EXTENDS A SOLID TILE','HIGH MAKES A SOLID TILE',&
       'PLACE ON SHUTTLE ORIGIN / HIGH RUNS MOTOR','A RUN / B REVERSE / LOW STOPS TAPE',&
       'HIGH FIRES ALONG ARROW FOR RANGE TILES','HIGH MAKES THIS TILE LETHAL',&
       'LIGHTS WHEN HIGH','A RED / B GREEN / C BLUE','SHOWS HEX 0 TO F / A IS BIT 0',&
       'FOUR LIGHTS / A IS BIT 0','HIGH PLAYS A TONE / PITCH IN HZ','ALL LOCKS MUST BE HIGH TO OPEN OUT',&
       'ZERO DELAY / JOIN AND BRANCH ANY NUMBER OF LEADS',&
       '12 OUTPUTS FROM ONE COLUMN / B FOR THE HOPPER AND PIN LIST',&
       '12 INPUTS / FIRE ADDS HOLES WITHOUT ERASING',&
       '8 OUTPUTS AND A SPROCKET / LOOPS RETURN TO THE FIRST FRAME',&
       'RECORD EIGHT SIGNALS AT ONCE / STEP TO THE NEXT FRAME',&
       'STORE OR FEED MEDIA / EJECT SELECTS CHUTE A OR B',&
       'MANUAL PUNCH AND TAPE SPLICER / STAND NEARBY AND PRESS B',&
       'BLANK CARDS / STOCK THE TRAY OR ENABLE FREE SUPPLY',&
       'BLANK TAPE / STOCK THE TRAY OR ENABLE FREE SUPPLY',&
       '12 NOTE GATES / OPEN SOUND FOR PRESETS AND ENVELOPES']
  integer,parameter :: instrument_count=18
  character(15),parameter :: voice_name(instrument_count)=[character(15)::'FELT PIANO','TINE PIANO','GLASS BELL',&
     'MUSIC BOX','DRAWBAR ORGAN','SILK STRINGS','PLUCK','BREATH FLUTE','CHIP LEAD','NARROW PULSE','SPACE CHOIR',&
     'TRIANGLE BASS','RUBBER BASS','KICK','SNARE','CLOSED HAT','CYMBAL','WIRE GUITAR']
  character(11),parameter :: shapes(0:9)=[character(11)::'SINE','TRIANGLE','PULSE','SAW','DRAWBARS','PHASE MOD',&
     'STRINGS','NOISE','BASS DRUM','SNARE']
  character(12),parameter :: sound_dial(16)=[character(12)::'INSTRUMENT','ROOT MIDI','READ AS','WAVE','FILTER',&
     'DETUNE','GAIN','PAN','ECHO','VIBRATO','PULSE WIDTH','ROOM','ATTACK','DECAY','SUSTAIN','RELEASE']
  integer,parameter :: knob_top(16)=[instrument_count-1,127,3,9,15,15,31,31,15,15,15,15,31,31,31,31]
  integer,parameter :: knob_offset(16)=[9,0,7,14,18,22,0,5,10,14,18,22,0,5,10,15], &
       knob_width(16)=[5,7,2,4,4,4,5,5,4,4,4,4,5,5,5,5]
  integer,parameter :: mute_bit=20,solo_bit=21,clear_bit=22,patch_mask=1048575
  type chip
     integer :: id=0,k=0,x=0,y=0,rot=0,arg=1,duty=1,initial=0
  end type
  type lead
     integer :: src=0,op=1,dst=0,ip=1,ch=1,bend=0
  end type
  type patch
     logical :: bench=.false.,wide=.false.
     integer :: bounds(5)=[-horizon,-horizon,horizon,horizon,64]
     integer :: n=0,m=0,serial=1,cols=0,rows=14
     type(chip),allocatable :: c(:)
     type(lead),allocatable :: l(:)
     type(consignment),allocatable :: stock(:)
  end type
  type gridmap
     integer,allocatable :: net(:),a(:),b(:)
     logical :: buzzers=.false.
     ! Audio routing metadata only. The CPU noise register and rewind tape
     ! still record the same last mechanical event in every listening mode.
     logical,allocatable :: music_head(:)
     integer :: other_clack=0
     integer :: motor(2)=0,bank=4
     integer,allocatable :: stations(:),chute(:,:),instruments(:)
  end type
  type(patch),target,save :: game_rack
  type(gridmap),target,save :: game_map
  type(patch),pointer,save :: rack=>game_rack
  type(gridmap),pointer,save :: wiring_map=>game_map
  integer(8),allocatable,save :: bits(:),history_bits(:,:),nextbits(:)
  integer,allocatable,save :: volts(:),manual(:),fields(:,:)
  integer :: layer=1
  logical,save :: interlock=.true.,hall_bus=.false.
  integer :: rack_epoch=0
contains
  include 'transport.inc'
  include 'instrument.inc'
  function standard_chip(k,x,y) result(p)
    integer k,x,y
    type(chip) p
    p=chip(0,k,x,y)
    select case(k)
    case(1,2,4:7)
       p%arg=2
    case(g_count,g_ray,g_near,g_beam)
       p%arg=4
    case(g_delay,g_timer,g_pulse)
       p%arg=30
    case(g_clock)
       p%arg=60; p%duty=30
    case(g_tone)
       p%arg=440
    case(g_voice)
       call set_patch(p,1,60,0)
    end select
  end function
  integer function minimum(k)
    integer k
    minimum=1
    if(any(k==[1,2,4,5,6,7,g_clock])) minimum=2
    if(k==g_tone) minimum=80
  end function
  integer function maximum(k)
    integer k
    maximum=1
    select case(k)
    case(1,2,4:7,g_count)
       maximum=4
    case(g_delay)
       maximum=60
    case(g_clock,g_timer,g_pulse)
       maximum=3600
    case(g_ray,g_near,g_beam)
       maximum=64
    case(g_reader:g_coil)
       maximum=3600
    case(g_tone)
       maximum=1600
    case(g_voice)
       maximum=67108864
    end select
  end function
  integer function inputs(p)
    type(chip) p
    inputs=1
    select case(p%k)
    case(1,2,4:7)
       inputs=p%arg
    case(g_toggle,g_sr,g_delay,g_timer,g_pulse,g_count,g_belt)
       inputs=2
    case(g_d,g_rgb)
       inputs=3
    case(g_digit,g_panel)
       inputs=4
    case(g_reader:g_coil)
       inputs=5
       if(p%k==g_punch.or.p%k==g_tpunch)inputs=6+channels(p%k)
    case(g_voice)
       inputs=12
    case(g_high:g_near)
       inputs=0
    end select
  end function
  integer function outputs(p)
    type(chip) p
    outputs=merge(1,0,p%k<g_door.or.p%k==g_joint)
    if(p%k==g_count) outputs=p%arg
    if(transport(p%k))outputs=channels(p%k)+8
  end function
  subroutine configure_budget
    character(16) value
    integer stat,n
    call get_environment_variable('PC66_LOGIC_K',value,status=stat)
    if(stat==0.and.len_trim(value)>0.and.verify(trim(value),'0123456789')==0) then
       read(value,*,iostat=stat) n
       if(stat==0) chip_limit=1024*max(1,min(n,128))
    endif
    lead_limit=4*chip_limit
    call get_environment_variable('PC66_TILES_K',value,status=stat)
    if(stat==0.and.len_trim(value)>0.and.verify(trim(value),'0123456789')==0)then
       read(value,*,iostat=stat)n
       if(stat==0)part_limit=1024*max(1,min(n,256))
    endif
    call get_environment_variable('PC66_REWIND_MB',value,status=stat)
    if(stat==0.and.len_trim(value)>0.and.verify(trim(value),'0123456789')==0) then
       read(value,*,iostat=stat) n
       if(stat==0) tape_budget=max(8,min(n,256))*1048576
    endif
  end subroutine
  logical function reserve(r,n,m,exact)
    type(patch) r
    integer n,m,u,v,stat
    logical,optional :: exact
    type(chip),allocatable :: c(:)
    type(lead),allocatable :: l(:)
    reserve=.false.
    if(n>chip_limit.or.m>lead_limit.or.min(n,m)<0) return
    u=0; v=0
    if(allocated(r%c)) u=size(r%c)
    if(allocated(r%l)) v=size(r%l)
    if(n>u) then
       u=merge(n,min(chip_limit,max(n,16,u+u/2)),present(exact))
       allocate(c(u),stat=stat)
       if(stat/=0) return
       if(r%n>0) c(:r%n)=r%c(:r%n)
       call move_alloc(c,r%c)
    endif
    if(m>v) then
       v=merge(m,min(lead_limit,max(m,16,v+v/2)),present(exact))
       allocate(l(v),stat=stat)
       if(stat/=0) return
       if(r%m>0) l(:r%m)=r%l(:r%m)
       call move_alloc(l,r%l)
    endif
    reserve=.true.
  end function
  ! Stable iterative radix pass. Imported identifiers never become array
  ! subscripts. Three ten-bit passes handle the entire unsigned domain.
  subroutine sorted_ids(r,idx,spatial,ok)
    type(patch),intent(in) :: r
    integer,allocatable :: idx(:),tmp(:)
    integer(8),allocatable :: key(:)
    integer i,k,count_at(0:1023),stat,shift,base,j
    logical spatial,ok
    ok=.false.
    if(allocated(idx)) deallocate(idx)
    allocate(idx(r%n),tmp(r%n),key(r%n),stat=stat)
    if(stat/=0) return
    do i=1,r%n
       idx(i)=i
       key(i)=r%c(i)%id
       if(spatial) key(i)=address(r%c(i)%x,r%c(i)%y)
    enddo
    do shift=0,merge(40,20,spatial),10
       count_at=0
       do i=1,r%n
          k=ibits(key(i),shift,10)
          count_at(k)=count_at(k)+1
       enddo
       base=0
       do i=0,1023
          j=count_at(i); count_at(i)=base; base=base+j
       enddo
       do i=1,r%n
          k=ibits(key(idx(i)),shift,10)
          count_at(k)=count_at(k)+1
          tmp(count_at(k))=idx(i)
       enddo
       idx=tmp
    enddo
    do i=2,r%n
       if(key(idx(i))==key(idx(i-1))) return
    enddo
    ok=.true.
  end subroutine
  integer function index_id(r,id,idx) result(i)
    type(patch),intent(in) :: r
    integer id
    integer,optional :: idx(:)
    integer a,b,m
    i=0
    if(r%n==0) return
    if(id>=1.and.id<=r%n) then
       if(r%c(id)%id==id) then
          i=id; return
       endif
    endif
    if(.not.present(idx)) then
       i=findloc(r%c(:r%n)%id,id,dim=1); return
    endif
    a=1; b=r%n
    do while(a<=b)
       m=(a+b)/2
       if(r%c(idx(m))%id==id) then
          i=idx(m); return
       else if(r%c(idx(m))%id<id) then
          a=m+1
       else
          b=m-1
       endif
    enddo
  end function
  integer function patch_width(r,width)
    type(patch),intent(in) :: r
    integer width
    patch_width=max(width,r%cols)
  end function
  integer function cell(r,x,y) result(i)
    type(patch),intent(in) :: r
    integer x,y
    do i=1,r%n
       if(r%c(i)%x==x.and.r%c(i)%y==y) return
    enddo
    i=0
  end function
  integer function initial_limit(p)
    type(chip) p
    initial_limit=0
    select case(p%k)
    case(g_reader:g_tpunch)
       initial_limit=4*merge(80,max_roll,channels(p%k)==12)-1
    case(g_voice)
       initial_limit=268435455
    case(g_bin:g_coil)
       initial_limit=3
    case(1:11,g_key)
       initial_limit=1
    case(g_count)
       initial_limit=2**p%arg-1
    case(g_clock)
       initial_limit=p%arg-1
    end select
  end function
  logical function safe_patch(r,width)
    type(patch),intent(in) :: r
    integer width,i,a,b
    logical,allocatable :: paths(:,:)
    integer,allocatable :: idx(:)
    logical ok
    safe_patch=.false.
    if(r%n<0.or.r%n>chips.or.r%m<0.or.r%m>leads.or.r%serial<1.or.r%serial>99999999) return
    if(r%n>chip_limit.or.r%m>lead_limit) return
    if(.not.r%bench.and..not.r%wide.and.r%m>4096) return
    if(any(r%bounds(:4)<-horizon).or.any(r%bounds(:4)>horizon))return
    if(r%bounds(1)>=r%bounds(3).or.r%bounds(2)>=r%bounds(4))return
    if(r%bounds(5)<4.or.r%bounds(5)>horizon)return
    if(r%cols/=0.and.(r%cols<32.or.r%cols>4096)) return
    if(r%rows<14.or.r%rows>4096) return
    if(.not.r%bench.and.(r%cols/=0.or.r%rows/=14)) return
    if(r%n==0) then
       safe_patch=r%m==0.and..not.allocated(r%stock); return
    endif
    if(.not.allocated(r%c)) return
    if(r%n>size(r%c)) return
    if(r%m>0) then
       if(.not.allocated(r%l)) return
       if(r%m>size(r%l)) return
    endif
    do i=1,r%n
       associate(p=>r%c(i))
         if(p%id<1.or.p%id>=r%serial.or.p%k<1.or.p%k>size(device)) return
         if(.not.within(p%x,p%y).or.p%rot<0.or.p%rot>3)return
         if(.not.r%wide.and.(p%x<0.or.p%x>=patch_width(r,width).or.p%y<2.or.p%y>=r%rows+2)) return
         if(p%arg<minimum(p%k).or.p%arg>maximum(p%k)) return
         if(p%initial<0.or.p%initial>initial_limit(p)) return
         if(p%k==g_voice)then
            if(p%duty<1.or.p%duty>67108864)return
            if(ibits(p%arg-1,9,5)>=instrument_count.or.ibits(p%arg-1,14,4)>9)return
         else if(p%k==g_reader.or.p%k==g_tread)then
            if(p%duty<1.or.p%duty>3)return
         else
            if(p%duty<1.or.p%duty>merge(p%arg-1,1,p%k==g_clock)) return
         endif
         if(.not.r%wide.and.any(p%k==[g_door,g_floor,g_bridge,g_belt,g_lift]).and.(p%x>=width.or.p%y>15)) return
       end associate
    enddo
    call sorted_ids(r,idx,.true.,ok)
    if(.not.ok) return
    call sorted_ids(r,idx,.false.,ok)
    if(.not.ok) return
    if(allocated(r%stock))then
       if(.not.safe_cargo(r,idx))return
    endif
    if(has_paper(r))then
       allocate(paths(2,r%n));paths=.false.
    endif
    do i=1,r%m
       associate(w=>r%l(i))
         a=index_id(r,w%src,idx); b=index_id(r,w%dst,idx)
         if(min(a,b)==0) return
         if(w%op<1.or.w%op>outputs(r%c(a)).or.w%ip<1.or.w%ip>inputs(r%c(b))) return
         if(w%ch<1.or.w%ch>5.or.w%bend<0.or.w%bend>1) return
         if(w%ch==5)then
            if(.not.transport(r%c(a)%k).or..not.transport(r%c(b)%k).or.w%op>2.or.w%ip/=1)return
            if(paths(w%op,a))return
            if(.not.any([r%c(a)%k,r%c(b)%k]==g_bin).and..not.any([r%c(a)%k,r%c(b)%k]==g_press))then
               if(channels(r%c(a)%k)/=channels(r%c(b)%k))return
            endif
            paths(w%op,a)=.true.
         endif
       end associate
    enddo
    safe_patch=.true.
  end function
  ! Union once, flatten to a single table lookup per terminal at run time.
  subroutine compile_patch(r,g)
    type(patch),intent(in) :: r
    type(gridmap),intent(out) :: g
    integer i,j,a,b,stat
    integer,allocatable :: idx(:)
    logical ok
    call sorted_ids(r,idx,.false.,ok)
    if(.not.ok) then
       memory_error=.true.; return
    endif
    if(has_paper(r))then
       g%bank=20
       allocate(g%chute(2,r%n),stat=stat)
       if(stat/=0)then
          memory_error=.true.;return
       endif
       g%chute=0
       ! Persistent serials break simultaneous delivery ties, never draw order.
       g%stations=pack(idx,transport(r%c(idx)%k))
    endif
    if(has_sound(r))g%bank=20
    if(r%n>0)then
       g%buzzers=any(r%c(:r%n)%k==g_tone)
       if(any(r%c(:r%n)%k==g_voice))g%instruments=pack(idx,r%c(idx)%k==g_voice)
    endif
    allocate(g%net(2*g%bank*r%n),g%a(r%m),g%b(r%m),stat=stat)
    if(stat/=0) then
       memory_error=.true.; return
    endif
    g%motor=0
    do i=1,size(g%net)
       g%net(i)=i
    enddo
    do i=1,r%n
       if(r%c(i)%k==g_joint) call join_pin((i-1)*2*g%bank+1,(2*i-1)*g%bank+1)
    enddo
    do i=1,r%m
       associate(w=>r%l(i))
         a=index_id(r,w%src,idx); b=index_id(r,w%dst,idx)
         g%a(i)=a; g%b(i)=b
         if(w%ch==5)then
            g%chute(w%op,a)=3*b-2
         else
            call join_pin((2*a-1)*g%bank+w%op,(2*b-2)*g%bank+w%ip)
         endif
       end associate
    enddo
    do i=1,size(g%net)
       j=i
       do while(g%net(j)/=j)
          j=g%net(j)
       enddo
       g%net(i)=j
    enddo
  contains
    subroutine join_pin(u,v)
      integer u,v,h,t
      h=u; t=v
      do while(g%net(h)/=h)
         g%net(h)=g%net(g%net(h)); h=g%net(h)
      enddo
      do while(g%net(t)/=t)
         g%net(t)=g%net(g%net(t)); t=g%net(t)
      enddo
      g%net(max(h,t))=min(h,t)
    end subroutine
  end subroutine
  ! Compare logical terminal partitions, independent of routing or lead order.
  logical function same_patch(r,s)
    type(patch),intent(in) :: r,s
    type(gridmap) g,h
    integer i,j,t,u,v,stat
    integer,allocatable :: forward(:),inverse(:),idx(:)
    logical ok
    same_patch=.false.
    if(has_sound(r).neqv.has_sound(s))return
    if(r%wide.neqv.s%wide)return
    if(any(r%bounds/=s%bounds))return
    if(r%n/=s%n.or.(r%bench.neqv.s%bench)) return
    if(.not.same_cargo(r,s))return
    if(has_paper(r).neqv.has_paper(s))return
    if(r%n>0) then
       if(r%bench) return
       call compile_patch(r,g); call compile_patch(s,h)
       if(memory_error) return
       allocate(forward(size(g%net)),inverse(size(g%net)),stat=stat)
       if(stat/=0) return
       call sorted_ids(s,idx,.false.,ok)
       if(.not.ok) return
       forward=0; inverse=0
       do i=1,r%n
          j=index_id(s,r%c(i)%id,idx)
          if(j==0) return
          associate(a=>r%c(i),b=>s%c(j))
            if(a%k/=b%k.or.a%arg/=b%arg.or.a%duty/=b%duty.or.a%initial/=b%initial) return
            if(a%k>=g_key.and.a%k<=g_spike.and.(a%x/=b%x.or.a%y/=b%y)) return
            if((a%k==g_beam.or.a%k==g_ray).and.a%rot/=b%rot) return
          end associate
          if(transport(r%c(i)%k))then
             if(i/=j.or.r%c(i)%x/=s%c(j)%x.or.r%c(i)%y/=s%c(j)%y)return
             if(any(g%chute(:,i)/=h%chute(:,j)))return
          endif
          do t=1,2*g%bank
             u=g%net(2*g%bank*(i-1)+t); v=h%net(2*g%bank*(j-1)+t)
             if(forward(u)/=0.and.forward(u)/=v.or.inverse(v)/=0.and.inverse(v)/=u) return
             forward(u)=v; inverse(v)=u
          enddo
       enddo
    endif
    same_patch=.true.
  end function
  subroutine drive
    integer i,j,u
    volts=0
    do i=1,rack%n
       if(rack%c(i)%k>=g_door.and.rack%c(i)%k<g_reader) cycle
       do j=1,outputs(rack%c(i))
          if(.not.btest(bits(i),j-1)) cycle
          u=wiring_map%net((2*i-1)*wiring_map%bank+j); volts(u)=1
       enddo
    enddo
  end subroutine
  integer function signal_at(i,p)
    integer i,p
    signal_at=volts(wiring_map%net((2*i-2)*wiring_map%bank+p))
  end function
  integer function sample_pins(i)
    integer i,j
    sample_pins=0
    do j=1,inputs(rack%c(i))
       if(signal_at(i,j)/=0) sample_pins=ibset(sample_pins,j-1)
    enddo
  end function
  subroutine bounds_of(p,x,y,u,v)
    type(chip) p
    integer x,y,u,v
    x=p%x*tile; y=p%y*tile; u=x+tile; v=y+tile
    if(p%k==g_beam.or.p%k==g_ray) then
       select case(p%rot)
       case(0)
          u=u+tile*(p%arg-1)
       case(1)
          v=v+tile*(p%arg-1)
       case(2)
          x=x-tile*(p%arg-1)
       case(3)
          y=y-tile*(p%arg-1)
       end select
    endif
  end subroutine
  logical function touching(p,who)
    type(chip) p
    integer who,x,y,u,v
    call bounds_of(p,x,y,u,v)
    if(who==0) then
       touching=has_unit.and.px+hw>x.and.px-hw<u.and.py>y.and.py-hh<v
    else
       touching=bx(who)+bw>x.and.bx(who)-bw<u.and.by(who)>y.and.by(who)-bh<v
    endif
  end function
  logical function occupied(p)
    type(chip) p
    integer j
    occupied=touching(p,0)
    do j=1,nb
       if(touching(p,j)) occupied=.true.
    enddo
  end function
  integer function material(x,y)
    integer x,y
    if(wide_world)then
       material=query(terrain,x,y)
    else
       material=0
       if(x>=0.and.x<columns.and.y>=0.and.y<=15)material=deck(x,y)
    endif
  end function
  subroutine write_tile(x,y,k)
    integer x,y,k
    if(wide_world)then
       call assign_cell(terrain,x,y,k)
    else
       deck(x,y)=k
    endif
  end subroutine
  subroutine energise(step)
    logical step
    integer i,k,j,t,a
    interlock=.true.
    call drive
    do i=1,rack%n
       associate(p=>rack%c(i))
         k=p%k
         if(k<g_door.or.transport(k)) cycle
         if(hall_bus.and.k/=g_voice.and.k/=g_tone.and.(k<g_lamp.or.k>g_panel))cycle
         if(k==g_lift) then
            do j=1,nl
               if(wiring_map%motor(j)/=i) cycle
               t=int(ishft(bits(i),-1)); a=signal_at(i,1)
               if(step) t=mod(t+a,2*(lp(j)+15))
               bits(i)=2*t+a
            enddo
            cycle
         endif
         bits(i)=sample_pins(i)
         select case(k)
         case(g_door,g_bridge,g_floor)
            if(k==g_door) bits(i)=1-bits(i)
            if(occupied(p)) bits(i)=0
            call write_tile(p%x,p%y,int(bits(i)))
         case(g_belt)
            call write_tile(p%x,p%y,merge(4+int(ibits(bits(i),1,1)),1,btest(bits(i),0)))
         case(g_exit)
            if(bits(i)==0) interlock=.false.
         end select
       end associate
    enddo
  end subroutine

  subroutine restore_board(saved_bits)
    integer(8) saved_bits(:)
    integer i
    bits(:rack%n)=saved_bits(:rack%n)
    call drive
    interlock=.true.
    do i=1,rack%n
       associate(p=>rack%c(i))
         select case(p%k)
         case(g_door,g_bridge,g_floor)
            call write_tile(p%x,p%y,int(bits(i)))
         case(g_belt)
            call write_tile(p%x,p%y,merge(4+int(ibits(bits(i),1,1)),1,btest(bits(i),0)))
         case(g_exit)
            if(bits(i)==0) interlock=.false.
         end select
       end associate
    enddo
  end subroutine
  subroutine power_on
    integer i,j
    rack_epoch=mod(rack_epoch,100000000)+1
    interlock=.true.
    if(rack%n==0) return
    manual=0
    if(allocated(freight%bin).or.allocated(wiring_map%stations))then
       if(.not.hall_bus)call forget_paper
       call load_stock(rack,freight)
       if(memory_error)return
    endif
    do i=1,rack%n
       associate(p=>rack%c(i))
         bits(i)=p%initial
         if(transport(p%k))then
            bits(i)=0
            if(freight%bin(3*i-1)%n>0)bits(i)=shiftl(int(p%initial/4,8),32)
            call reader_signals(i)
         endif
         if(p%k==g_high) bits(i)=1
         if(p%k==g_clock) bits(i)=p%initial*2+merge(1,0,p%initial<p%duty)
         if(p%k==g_lift.and..not.hall_bus) then
            do j=1,nl
               if(lx(j)==tile*p%x.and.ly(j)==tile*p%y) wiring_map%motor(j)=i
            enddo
         endif
       end associate
    enddo
    call energise(.false.)
  end subroutine
  ! Whole fields never straddle two words. A NAND needs one bit while
  ! a sixty-stage delay line needs sixty. Skip all tape allocation for previews.
  integer function field_width(p)
    type(chip) p
    field_width=1
    select case(p%k)
    case(g_count,g_toggle,g_d,g_rise,g_fall)
       field_width=5
    case(g_delay)
       field_width=p%arg
    case(g_clock,g_timer)
       field_width=13
    case(g_pulse)
       field_width=17
    case(g_lift)
       field_width=12
    case(g_reader:g_coil)
       field_width=64
    case(g_voice)
       field_width=12
    case(g_belt,g_panel,g_digit,g_rgb)
       field_width=4
    end select
  end function
  subroutine allocate_tape
    integer stat
    rewind_slots=900
    if(rack%n==0) return
    ! A shared recording contains rewind commands. Every supported local
    ! budget can hold the same 8 MiB of playable circuit frames.
    rewind_slots=min(900,merge(8388608,tape_budget, &
         (rack%wide.or.allocated(wiring_map%stations)).and..not.rack%bench)/(8*words_used))
    if(allocated(history_bits)) then
       if(size(history_bits,1)==words_used.and.size(history_bits,2)==rewind_slots) return
       deallocate(history_bits)
    endif
    allocate(history_bits(words_used,rewind_slots),stat=stat)
    if(stat/=0) then
       memory_error=.true.; rewind_slots=0
    else
       history_bits=0
    endif
  end subroutine
  subroutine pack_frame(slot_no)
    integer slot_no,i,w
    if(allocated(freight%bin))call paper_frame(slot_no)
    do i=1,rack%n
       w=fields(1,i)
       ! Whole transport words are already aligned. Copy directly, including
       ! the high phase bit, without constructing a full-width shift mask.
       if(fields(3,i)==64)then
          history_bits(w,slot_no)=bits(i)
       else
          call mvbits(bits(i),0,fields(3,i),history_bits(w,slot_no),fields(2,i))
       endif
    enddo
    do i=1,size(probes)
       if(probes(i)>0.and.probes(i)<=size(wiring_map%net)) probe_trace(i,slot_no)=volts(wiring_map%net(probes(i)))
    enddo
  end subroutine
  subroutine unpack_frame(slot_no)
    integer slot_no,i
    if(allocated(freight%bin))call undo_paper(slot_no)
    do i=1,rack%n
       if(fields(3,i)==64)then
          nextbits(i)=history_bits(fields(1,i),slot_no)
       else
          nextbits(i)=ibits(history_bits(fields(1,i),slot_no),fields(2,i),fields(3,i))
       endif
    enddo
    call restore_board(nextbits)
  end subroutine
  logical function still_connected(r)
    type(patch) r
    integer i
    still_connected=.false.
    if(allocated(wiring_map%stations).or.has_sound(r).or.has_sound(rack))return
    if(r%n/=rack%n.or.r%m/=rack%m.or.r%n==0) return
    do i=1,r%n
       associate(p=>r%c(i),q=>rack%c(i))
         if(p%id/=q%id.or.p%k/=q%k.or.p%arg/=q%arg) return
       end associate
    enddo
    do i=1,r%m
       associate(p=>r%l(i),q=>rack%l(i))
         if(p%src/=q%src.or.p%op/=q%op.or.p%dst/=q%dst.or.p%ip/=q%ip) return
       end associate
    enddo
    still_connected=.true.
  end function
  subroutine mount(r)
    type(patch) r
    integer n,i,h,w,stat
    type(gridmap) temp
    rack_epoch=mod(rack_epoch,100000000)+1
    preview_valid=.false.;viewport_valid=.false.
    memory_error=.false.
    n=r%n
    if(n==0) then
       call unplug
       rack=r; return
    endif
    if(still_connected(r)) then
       rack%c(:n)=r%c(:n)
       if(r%m>0) rack%l(:r%m)=r%l(:r%m)
       rack%wide=r%wide; rack%bounds=r%bounds
       rack%cols=r%cols; rack%rows=r%rows; rack%bench=r%bench; rack%serial=r%serial
       wiring_map%motor=0
       return
    endif
    call compile_patch(r,temp)
    if(memory_error) then
       call unplug; return
    endif
    if(allocated(bits)) deallocate(bits)
    if(allocated(nextbits)) deallocate(nextbits)
    if(allocated(volts)) deallocate(volts)
    if(allocated(manual)) deallocate(manual)
    if(allocated(fields)) deallocate(fields)
    allocate(bits(n),nextbits(n),volts(size(temp%net)),manual(n),fields(3,n),stat=stat)
    if(stat/=0) then
       memory_error=.true.; call unplug; return
    endif
    ! Mark the reader data nets feeding a rack, including passive junctions.
    ! The new voltage table is scratch until power_on. Do this once per mount.
    if(r%bench.and.allocated(temp%instruments).and.allocated(temp%stations))then
       allocate(temp%music_head(n),stat=stat)
       if(stat/=0)then
          memory_error=.true.;call unplug;return
       endif
       temp%music_head=.false.;volts=0
       do i=1,size(temp%instruments)
          h=2*temp%bank*(temp%instruments(i)-1)
          do w=1,12
             volts(temp%net(h+w))=1
          enddo
       enddo
       do i=1,n
          if(r%c(i)%k/=g_reader.and.r%c(i)%k/=g_tread)cycle
          h=(2*i-1)*temp%bank
          temp%music_head(i)=any(volts(temp%net(h+1:h+channels(r%c(i)%k)))/=0)
       enddo
       volts=0
    endif
    call move_alloc(temp%music_head,wiring_map%music_head)
    wiring_map%buzzers=temp%buzzers
    wiring_map%bank=temp%bank
    call move_alloc(temp%instruments,wiring_map%instruments)
    call move_alloc(temp%stations,wiring_map%stations)
    call move_alloc(temp%chute,wiring_map%chute)
    if(allocated(rack%stock))deallocate(rack%stock)
    if(allocated(r%stock))rack%stock=r%stock
    call move_alloc(temp%net,wiring_map%net)
    call move_alloc(temp%a,wiring_map%a)
    call move_alloc(temp%b,wiring_map%b)
    wiring_map%motor=0
    if(.not.reserve(rack,n,r%m,.true.)) then
       memory_error=.true.; call unplug; return
    endif
    rack%n=n; rack%m=r%m; rack%c(:n)=r%c(:n)
    if(r%m>0) rack%l(:r%m)=r%l(:r%m)
    rack%wide=r%wide; rack%bounds=r%bounds
       rack%cols=r%cols; rack%rows=r%rows; rack%bench=r%bench; rack%serial=r%serial
    words_used=1; h=0
    do i=1,n
       w=field_width(r%c(i))
       if(h+w>64) then
          words_used=words_used+1; h=0
       endif
       fields(:,i)=[words_used,h,w]; h=h+w
    enddo
  end subroutine
  subroutine unplug
    preview_valid=.false.;viewport_valid=.false.
    if(allocated(freight%bin))then
       freight=inventory();if(.not.hall_bus)call forget_paper
    endif
    wiring_map=gridmap()
    rack=patch(); interlock=.true.; wiring_map%motor=0; words_used=0; rewind_slots=900
  end subroutine
  logical function within_reach(p)
    type(chip) p
    within_reach=has_unit.and.abs(px-p%x*tile-128)<304.and.abs(py-(p%y+1)*tile)<256
  end function
  ! Bits 0..3 are output pins. Bit 4 remembers an edge input. Delay
  ! lines instead shift a whole bit vector towards their single output.
  subroutine clock_board(exchange)
    integer exchange,i,j,a,b,c,d,u,t,k,z
    logical trigger,weight
    clack=0;wiring_map%other_clack=0
    if(allocated(wiring_map%stations))call run_paper
    do i=1,rack%n
       associate(p=>rack%c(i))
         k=p%k
         if(k>=g_door) cycle
         if(hall_bus.and.k>=g_plate)then
            nextbits(i)=0;cycle
         endif
         u=sample_pins(i)
         a=iand(u,1); b=ibits(u,1,1); c=ibits(u,2,1)
         z=int(iand(bits(i),15_8)); d=z
         trigger=a==1.and..not.btest(bits(i),4)
         select case(k)
         case(g_and,g_nand)
            d=merge(1,0,popcnt(u)==p%arg)
            if(k==g_nand) d=1-d
         case(g_or,g_nor)
            d=min(1,u)
            if(k==g_nor) d=1-d
         case(g_xor,g_xnor)
            d=mod(popcnt(u),2)
            if(k==g_xnor) d=1-d
         case(g_buf,g_not)
            d=merge(a,1-a,k==g_buf)
         case(g_toggle,g_count)
            if(trigger) d=mod(z+1,2**p%arg)
            if(b==1) d=0
            d=d+16*a
         case(g_sr)
            if(a==1) d=1
            if(b==1) d=0
         case(g_d)
            if(b==1.and..not.btest(bits(i),4)) d=a
            if(c==1) d=0
            d=d+16*b
         case(g_delay)
            nextbits(i)=ishft(bits(i),-1)
            if(a==1) nextbits(i)=ibset(nextbits(i),p%arg-1)
            if(b==1) nextbits(i)=0
            cycle
         case(g_clock)
            t=mod(int(bits(i)/2)+1,p%arg)
            if(a==1) t=0
            d=2*t+merge(1,0,t<p%duty)
         case(g_timer)
            t=min(p%arg,int(bits(i)/2)+1)
            if(a==0.or.b/=0) t=0
            d=2*t+merge(1,0,t==p%arg)
         case(g_pulse)
            t=max(0,int(bits(i)/32)-1)
            if(trigger) t=p%arg
            if(b/=0) t=0
            d=32*t+16*a+min(1,t)
         case(g_rise,g_fall)
            d=16*a+merge(1,0,merge(trigger,a==0.and.btest(bits(i),4),k==g_rise))
         case(g_key,g_button)
            trigger=manual(i)/=0.or.(exchange/=0.and.within_reach(p))
            if(k==g_button) d=merge(1,0,trigger)
            if(k==g_key.and.trigger) d=1-z
            if(trigger.and..not.hall_bus) noise=5
         case(g_plate)
            weight=touching(p,0).and.py==(p%y+1)*tile.and.ground/=0
            do j=1,nb
               if(touching(p,j).and.by(j)==(p%y+1)*tile) weight=.true.
            enddo
            d=merge(1,0,weight)
         case(g_body)
            d=merge(1,0,touching(p,0))
         case(g_core)
            d=0
            do j=1,nb
               if(touching(p,j)) d=1
            enddo
         case(g_socket)
            d=0
            do j=1,nb
               if(cell_of(padx(j))==p%x.and.pady(j)==(p%y+1)*tile.and.any(plug==j)) d=1
            enddo
         case(g_tube)
            d=tube
         case(g_card)
            d=min(phase,1)
         case(g_ray)
            d=merge(1,0,occupied(p))
         case(g_near)
            d=merge(1,0,has_unit.and.int(px-p%x*tile-128,8)**2+int(py-(p%y+1)*tile,8)**2<=(tile*p%arg)**2)
         end select
         nextbits(i)=d
       end associate
    enddo
    do i=1,rack%n
       if(rack%c(i)%k<g_door) bits(i)=nextbits(i)
    enddo
    manual(:rack%n)=0
    call energise(.true.)
    if(.not.hall_bus.and.clack>0.and.noise==0.and.mod(ticks,3)==0)noise=clack
  end subroutine
  subroutine check_live
    integer i
    do i=1,rack%n
       if(rack%c(i)%k/=g_spike.and.rack%c(i)%k/=g_beam) cycle
       if(bits(i)/=0.and.touching(rack%c(i),0)) dead=1
    enddo
  end subroutine
  subroutine mix_tones(samples)
    integer(2) samples(:)
    integer i,j,k,n
    integer,save,target :: phase_bank(3,2)=0
    integer,pointer :: oscillator(:)
    oscillator=>phase_bank(:,merge(2,1,hall_bus))
    n=0
    do i=1,rack%n
       if(rack%c(i)%k/=g_tone.or.bits(i)==0) cycle
       n=n+1
       do j=1,size(samples)
          oscillator(n)=mod(oscillator(n)+rack%c(i)%arg,48000)
          k=int(samples(j))+(abs(oscillator(n)-24000)-12000)/8
          samples(j)=min(32767,max(-32767,k))
       enddo
       if(n==3) exit
    enddo
  end subroutine
end module
