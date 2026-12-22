! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! A socket is a physical junction. Wire crossings between sockets are insulated.
module logic
  implicit none
  include 'machine.inc'
  integer,parameter :: chips=384,leads=1024,pins=8*chips
  integer,parameter :: g_and=1,g_or=2,g_not=3,g_nand=4,g_nor=5,g_xor=6,g_xnor=7,g_buf=8, &
       g_toggle=9,g_sr=10,g_d=11,g_delay=12,g_clock=13,g_timer=14,g_pulse=15,g_rise=16,g_fall=17,g_count=18, &
       g_high=19,g_low=20,g_key=21,g_button=22,g_plate=23,g_body=24,g_core=25,g_socket=26,g_tube=27, &
       g_card=28,g_ray=29,g_near=30,g_door=31,g_bridge=32,g_floor=33,g_lift=34,g_belt=35,g_beam=36, &
       g_spike=37,g_lamp=38,g_rgb=39,g_digit=40,g_panel=41,g_tone=42,g_exit=43,g_joint=44
  character(13),parameter :: device(44)=[character(13)::&
       'AND','OR','NOT','NAND','NOR','XOR','XNOR','BUFFER','TOGGLE','SR LATCH','D FLIP FLOP','DELAY',&
       'CLOCK','TIMER','PULSE','RISING EDGE','FALLING EDGE','COUNTER','HIGH','LOW','SWITCH','BUTTON',&
       'PLATE','UNIT SENSOR','CORE SENSOR','SOCKET SENSOR','TUBE SENSOR','CARD SENSOR','LIGHT CURTAIN',&
       'PROXIMITY','DOOR','BRIDGE','PLATFORM','SHUTTLE DRIVE','TAPE DRIVE','LASER','HOT TILE','LAMP',&
       'COLOUR LAMP','HEX DIGIT','BIT PANEL','BUZZER','OUT LOCK','JUNCTION']
  character(64),parameter :: legend(44)=[character(64)::&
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
       'ZERO DELAY / JOIN AND BRANCH ANY NUMBER OF LEADS']
  type chip
     integer :: id=0,k=0,x=0,y=0,rot=0,arg=1,duty=1,initial=0
  end type
  type lead
     integer :: src=0,op=1,dst=0,ip=1,ch=1,bend=0
  end type
  type patch
     logical :: bench=.false.
     integer :: n=0,m=0,serial=1
     type(chip) :: c(chips)
     type(lead) :: l(leads)
  end type
  type gridmap
     integer :: net(pins),a(leads),b(leads),motor(2)
  end type
  type(patch),save :: rack
  type(gridmap),save :: wiring_map
  integer(8),save :: bits(chips)=0,history_bits(chips,900),nextbits(chips)
  integer,save :: volts(pins)=0,manual(chips)=0,layer=1
  logical,save :: interlock=.true.
contains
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
    case(g_tone)
       maximum=1600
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
    case(g_high:g_near)
       inputs=0
    end select
  end function
  integer function outputs(p)
    type(chip) p
    outputs=merge(1,0,p%k<g_door.or.p%k==g_joint)
    if(p%k==g_count) outputs=p%arg
  end function
  integer function index_id(r,id) result(i)
    type(patch),intent(in) :: r
    integer id
    i=findloc(r%c(:r%n)%id,id,dim=1)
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
    safe_patch=.false.
    if(r%n<0.or.r%n>chips.or.r%m<0.or.r%m>leads.or.r%serial<1.or.r%serial>99999999) return
    do i=1,r%n
       associate(p=>r%c(i))
         if(p%id<1.or.p%id>=r%serial.or.p%k<1.or.p%k>size(device)) return
         if(p%x<0.or.p%x>=width.or.p%y<2.or.p%y>15.or.p%rot<0.or.p%rot>3) return
         if(p%arg<minimum(p%k).or.p%arg>maximum(p%k)) return
         if(p%initial<0.or.p%initial>initial_limit(p)) return
         if(p%duty<1.or.p%duty>merge(p%arg-1,1,p%k==g_clock)) return
         if(index_id(r,p%id)/=i.or.cell(r,p%x,p%y)/=i) return
       end associate
    enddo
    do i=1,r%m
       associate(w=>r%l(i))
         a=index_id(r,w%src); b=index_id(r,w%dst)
         if(min(a,b)==0) return
         if(w%op<1.or.w%op>outputs(r%c(a)).or.w%ip<1.or.w%ip>inputs(r%c(b))) return
         if(w%ch<1.or.w%ch>4.or.w%bend<0.or.w%bend>1) return
       end associate
    enddo
    safe_patch=.true.
  end function
  ! Union once, flatten to a single table lookup per terminal at run time.
  subroutine compile_patch(r,g)
    type(patch),intent(in) :: r
    type(gridmap) g
    integer i,j,a,b
    g%motor=0
    do i=1,8*r%n
       g%net(i)=i
    enddo
    do i=1,r%n
       if(r%c(i)%k==g_joint) call join_pin(i*8-7,i*8-3)
    enddo
    do i=1,r%m
       associate(w=>r%l(i))
         a=index_id(r,w%src); b=index_id(r,w%dst)
         g%a(i)=a; g%b(i)=b
         call join_pin(8*a-4+w%op,8*b-8+w%ip)
       end associate
    enddo
    do i=1,8*r%n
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
         h=g%net(h)
      enddo
      do while(g%net(t)/=t)
         t=g%net(t)
      enddo
      g%net(max(h,t))=min(h,t)
    end subroutine
  end subroutine
  ! Compare logical terminal partitions, independent of routing or lead order.
  logical function same_patch(r,s)
    type(patch),intent(in) :: r,s
    type(gridmap) g,h
    integer i,j,t,u,v,forward(pins),inverse(pins)
    same_patch=.false.
    if(r%n/=s%n.or.(r%bench.neqv.s%bench)) return
    if(r%n>0) then
       call compile_patch(r,g); call compile_patch(s,h)
       forward=0; inverse=0
       do i=1,r%n
          j=index_id(s,r%c(i)%id)
          if(j==0) return
          associate(a=>r%c(i),b=>s%c(j))
            if(a%k/=b%k.or.a%arg/=b%arg.or.a%duty/=b%duty.or.a%initial/=b%initial) return
            if(a%k>=g_key.and.a%k<=g_spike.and.(a%x/=b%x.or.a%y/=b%y)) return
            if((a%k==g_beam.or.a%k==g_ray).and.a%rot/=b%rot) return
          end associate
          do t=1,8
             u=g%net(8*(i-1)+t); v=h%net(8*(j-1)+t)
             if(forward(u)/=0.and.forward(u)/=v.or.inverse(v)/=0.and.inverse(v)/=u) return
             forward(u)=v; inverse(v)=u
          enddo
       enddo
    endif
    same_patch=.true.
  end function
  subroutine drive
    integer i,j,u
    volts(:8*rack%n)=0
    do i=1,rack%n
       if(rack%c(i)%k>=g_door) cycle
       do j=1,outputs(rack%c(i))
          if(.not.btest(bits(i),j-1)) cycle
          u=wiring_map%net(i*8-4+j); volts(u)=1
       enddo
    enddo
  end subroutine
  integer function signal_at(i,p)
    integer i,p
    signal_at=volts(wiring_map%net(8*i-8+p))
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
       touching=sx>=0.and.px+hw>x.and.px-hw<u.and.py>y.and.py-hh<v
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
  subroutine energise(step)
    logical step
    integer i,k,j,t,a
    interlock=.true.
    call drive
    do i=1,rack%n
       associate(p=>rack%c(i))
         k=p%k
         if(k<g_door) cycle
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
            deck(p%x,p%y)=int(bits(i))
         case(g_belt)
            deck(p%x,p%y)=merge(4+int(ibits(bits(i),1,1)),1,btest(bits(i),0))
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
            deck(p%x,p%y)=int(bits(i))
         case(g_belt)
            deck(p%x,p%y)=merge(4+int(ibits(bits(i),1,1)),1,btest(bits(i),0))
         case(g_exit)
            if(bits(i)==0) interlock=.false.
         end select
       end associate
    enddo
  end subroutine
  subroutine power_on
    integer i,j
    manual=0
    interlock=.true.
    if(rack%n==0) return
    do i=1,rack%n
       associate(p=>rack%c(i))
         bits(i)=p%initial
         if(p%k==g_high) bits(i)=1
         if(p%k==g_clock) bits(i)=p%initial*2+merge(1,0,p%initial<p%duty)
         if(p%k==g_lift) then
            do j=1,nl
               if(lx(j)==tile*p%x.and.ly(j)==tile*p%y) wiring_map%motor(j)=i
            enddo
         endif
       end associate
    enddo
    call energise(.false.)
  end subroutine
  subroutine mount(r)
    type(patch) r
    rack=r
    call compile_patch(rack,wiring_map)
  end subroutine
  subroutine unplug
    rack%n=0; rack%m=0; rack%bench=.false.; interlock=.true.; wiring_map%motor=0
  end subroutine
  logical function within_reach(p)
    type(chip) p
    within_reach=sx>=0.and.abs(px-p%x*tile-128)<304.and.abs(py-(p%y+1)*tile)<256
  end function
  ! Bits 0..3 are output pins. Bit 4 remembers an edge input. Delay
  ! lines instead shift a whole bit vector towards their single output.
  subroutine clock_board(exchange)
    integer exchange,i,j,a,b,c,d,u,t,k,z
    logical trigger,weight
    do i=1,rack%n
       associate(p=>rack%c(i))
         k=p%k
         if(k>=g_door) cycle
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
            if(trigger) noise=5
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
               if(padx(j)/tile==p%x.and.pady(j)==(p%y+1)*tile.and.any(plug==j)) d=1
            enddo
         case(g_tube)
            d=tube
         case(g_card)
            d=min(phase,1)
         case(g_ray)
            d=merge(1,0,occupied(p))
         case(g_near)
            d=merge(1,0,sx>=0.and.(px-p%x*tile-128)**2+(py-(p%y+1)*tile)**2<=(tile*p%arg)**2)
         end select
         nextbits(i)=d
       end associate
    enddo
    do i=1,rack%n
       if(rack%c(i)%k<g_door) bits(i)=nextbits(i)
    enddo
    manual(:rack%n)=0
    call energise(.true.)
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
    integer,save :: oscillator(3)=0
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
