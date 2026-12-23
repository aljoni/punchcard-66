! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! The compiler owns this temporary score only while the import panel is open.
module midi_press
  use music_press
  use voices,only:voice_limit
  implicit none
  private
  integer,parameter,public :: clock_auto=1,clock_economy=2,clock_precision=3,clock_manual=4,clock_max=120
  integer,parameter,public :: midi_bytes=4194304
  integer,parameter :: max_events=131072,tracks_max=128,notes_max=32768,rows_max=256
  type event_rec
     integer :: at=0,track=0,cmd=0,a=0,b=0
  end type
  type part_voice
     integer :: track=0,channel=0,program=0,suggest=0,pan=16,previous=0
     logical :: enabled=.true.
     integer :: offset=0,hits=0,low=127,high=0
     type(chip) :: sound
  end type
  type strike_rec
     integer :: at=0,stop=0,key=0,vel=0,part=0,channel=0,model=0,link=0,pan=16,seat=0
     ! Exact time in microseconds times PPQ. The legacy path still uses ms.
     integer(8) :: rise=-1,fall=-1
  end type
  type,public :: transcription
     integer(8) :: stop_time=-1
     integer :: seats=0
     type(part_voice),allocatable :: desk(:)
     type(strike_rec),allocatable :: notes(:)
     integer :: n=0,ppq=0,tempo=120,tempos=0,meter(2)=[4,4],duration=0,missed=0,bends=0,repairs=0,tracks=0
     integer :: per_track(tracks_max)=0,program(16)=0,used(16)=0
     character(24) :: names(tracks_max)=''
  end type
  type,public :: choices_music
     integer :: part=0,channel=0,transpose=0,period=5,speed=100
     logical :: cycle=.true.,strip=.false.
     integer :: timing=clock_manual
  end type
  type,public :: estimate
     integer :: n=0,width=0,lanes=0,peak=0,lo=127,hi=0,moved=0,clamped=0
     integer :: seat(rows_max)=0,model(rows_max)=0,channel(rows_max)=0,pan(rows_max)=0
     integer :: attacks(234)=0
     integer :: period=0,pad=0,collapsed=0,stretched=0,limited=0
     integer :: mean_us=0,worst_us=0,release_us=0
     integer(8) :: errors(4)=0,slip=0
     integer :: devices=0,cables=0,breadth=0,height=0,bytes=0
     character(60) :: issue=''
  end type
  public :: parse_smf,compile_smf,lane_chip
contains
  ! Stable order at equal timestamps is original track, then byte order.
  subroutine sort_events(ev,n,ok)
    type(event_rec) ev(:)
    type(event_rec),allocatable::tmp(:)
    integer n,stride,l,m,r,i,j,k,stat
    logical ok
    allocate(tmp(n),stat=stat)
    ok=stat==0
    if(.not.ok)return
    stride=1
    do while(stride<n)
       do l=1,n,stride*2
          m=min(n+1,l+stride);r=min(n+1,l+stride*2)
          i=l;j=m
          do k=l,r-1
             if(j>=r)then
                tmp(k)=ev(i);i=i+1
             else if(i>=m)then
                tmp(k)=ev(j);j=j+1
             else if(ev(i)%at<=ev(j)%at)then
                tmp(k)=ev(i);i=i+1
             else
                tmp(k)=ev(j);j=j+1
             endif
          enddo
       enddo
       ev(:n)=tmp;stride=stride*2
    enddo
  end subroutine
  integer function map_program(program,ch,key)
    integer program,ch,key
    integer,parameter::family(0:15)=[1,4,5,18,12,6,11,9,8,8,10,11,3,7,15,16]
    map_program=family(program/8)
    if(program==4.or.program==5)map_program=2
    if(ch==10)then
       map_program=15
       if(key<=36)map_program=14
       if(any(key==[42,44,46]))map_program=16
       if(any(key==[49,51,52,55,57,59]))map_program=17
    endif
  end function
  subroutine parse_smf(data,s,msg)
    character(*),intent(in)::data
    type(transcription),intent(out)::s
    character(*) msg
    type(event_rec),allocatable :: ev(:)
    integer pos,last,fmt,tk,span,cmd,run,i,j,k,n,a,b,h,sz,step,t,stat,z,hi,at,ch,tempo,last_at,ms
    integer chair(128,16),chair_no,tone
    integer start(0:127,16),tail(0:127,16),pedal(16),defer(16),vol(16),pan(16),pg(16),marks,ctr
    real(8) clock
    integer(8) pulse_time
    logical ok,ended
    msg='CHOOSE A VALID FORMAT 0 OR 1 MIDI FILE UNDER 4 MB'
    last=len(data)
    if(last<22.or.last>midi_bytes)return
    if(data(:4)/='MThd')return
    pos=5;ok=.true.;span=chunk_size()
    if(.not.ok.or.span<6.or.span>last-8)return
    fmt=word();s%tracks=word();s%ppq=word()
    msg='NEED MIDI 0 OR 1 / PPQ CLOCK / UP TO 128 TRACKS'
    if(fmt>1.or.s%tracks<1.or.s%tracks>tracks_max.or.(fmt==0.and.s%tracks/=1))return
    if(s%ppq<1.or.s%ppq>32767)return
    pos=9+span
    allocate(ev(min(max_events,len(data))),stat=stat)
    msg='NOT ENOUGH MEMORY FOR IMPORT'
    if(stat/=0)return
    n=0;marks=0
    do tk=1,s%tracks
       msg='TRUNCATED OR DAMAGED TRACK '//num(tk)
       last=len(data)
       if(pos+7>last)return
       if(data(pos:pos+3)/='MTrk')return
       pos=pos+4;span=chunk_size()
       if(.not.ok.or.span<4.or.span>last-pos+1)return
       last=pos+span-1;t=0;run=0;ended=.false.
       do while(pos<=last)
          step=vlq()
          if(.not.ok.or.step>500000000-t.or.pos>last)return
          t=t+step
          cmd=byte()
          if(cmd<128)then
             if(run==0)return
             pos=pos-1;cmd=run
          endif
          a=0;b=0
          if(cmd>=240)then
             run=0
             if(cmd==255)then
                k=byte();sz=vlq()
                if(.not.ok.or.sz>last-pos+1)return
                select case(k)
                case(47)
                   if(sz/=0.or.pos/=last+1)return
                   ended=.true.
                case(81)
                   if(sz/=3)return
                   a=byte();a=a*256+byte();a=a*256+byte()
                   if(a<=0)return
                   cmd=256
                case(88)
                   if(sz/=4)return
                   a=byte();b=byte()
                   if(b>7.or.a==0)return
                   pos=pos+2;cmd=257
                case(3)
                   do i=1,min(24,sz)
                      j=ichar(data(pos+i-1:pos+i-1))
                      s%names(tk)(i:i)=achar(merge(j,63,j>=32.and.j<=126))
                   enddo
                   pos=pos+sz;cycle
                case default
                   if(k>9)s%missed=s%missed+1
                   pos=pos+sz;cycle
                end select
             else if(cmd==240.or.cmd==247)then
                sz=vlq()
                if(.not.ok.or.sz>last-pos+1)return
                s%missed=s%missed+1;pos=pos+sz;cycle
             else
                return
             endif
          else
             run=cmd;hi=cmd/16;a=byte()
             if(hi/=12.and.hi/=13)b=byte()
             if(.not.ok.or.max(a,b)>127)return
             if(hi==9.and.b/=0)marks=marks+1
          endif
          if(n>=size(ev).or.marks>notes_max)then
             msg='TOO MANY EVENTS / EXPORT A SHORTER SECTION';return
          endif
          n=n+1;ev(n)=event_rec(t,tk,cmd,a,b)
       enddo
       if(.not.ended)return
    enddo
    if(pos/=len(data)+1)return
    msg='NO NOTES IN THIS FILE'
    if(marks==0)return
    call sort_events(ev,n,ok)
    allocate(s%notes(marks),s%desk(marks),stat=stat)
    if(stat/=0.or..not.ok)then
       msg='NOT ENOUGH MEMORY FOR NOTES';return
    endif
    chair=0;start=0;tail=0;pedal=0;defer=0;pg=0;pan=16;vol=127
    tempo=500000;clock=0;last_at=0;pulse_time=0
    do i=1,n
       associate(e=>ev(i))
         pulse_time=pulse_time+int(e%at-last_at,8)*tempo
         clock=clock+dble(e%at-last_at)*tempo/(s%ppq*1000.d0)
         last_at=e%at
         if(clock>3600000.d0)then
            msg='MORE THAN ONE HOUR / IMPORT A SHORTER SECTION';return
         endif
         ms=nint(clock);a=e%a;b=e%b;ch=mod(e%cmd,16)+1
         if(e%cmd==256)then
            tempo=a;s%tempos=s%tempos+1
            if(s%tempos==1)s%tempo=nint(60000000.d0/tempo)
            cycle
         else if(e%cmd==257)then
            if(any(s%meter/=[a,2**b]).and.s%n>0)s%missed=s%missed+1
            s%meter=[a,2**b];cycle
         else if(e%cmd==255)then
            cycle
         endif
         hi=e%cmd/16
         if(hi==9.and.b==0)hi=8
         select case(hi)
         case(9)
            s%n=s%n+1;j=s%n
            s%per_track(e%track)=s%per_track(e%track)+1
            s%used(ch)=s%used(ch)+1;s%program(ch)=pg(ch)+1
            tone=map_program(pg(ch),ch,a)
            chair_no=chair(e%track,ch)
            do while(chair_no/=0)
               if(s%desk(chair_no)%program==pg(ch)+1.and.s%desk(chair_no)%suggest==tone)exit
               chair_no=s%desk(chair_no)%previous
            enddo
            if(chair_no==0)then
               s%seats=s%seats+1;chair_no=s%seats
               associate(m=>s%desk(chair_no))
                 m%track=e%track;m%channel=ch;m%program=pg(ch)+1;m%suggest=tone;m%pan=pan(ch)
                 m%previous=chair(e%track,ch);chair(e%track,ch)=chair_no
                 call set_patch(m%sound,tone,60,2)
                 call set_knob(m%sound,8,m%pan)
               end associate
            endif
            associate(m=>s%desk(chair_no))
              m%hits=m%hits+1;m%low=min(m%low,a);m%high=max(m%high,a)
            end associate
            s%notes(j)=strike_rec(ms,0,a,b*vol(ch)/127,e%track,ch,tone,0,pan(ch),chair_no,pulse_time,-1_8)
            if(start(a,ch)>0)then
               s%notes(tail(a,ch))%link=j
            else
               start(a,ch)=j
            endif
            tail(a,ch)=j
         case(8)
            j=start(a,ch)
            if(j==0)then
               s%repairs=s%repairs+1;cycle
            endif
            start(a,ch)=s%notes(j)%link
            if(pedal(ch)/=0.and.ch/=10)then
               s%notes(j)%link=defer(ch);defer(ch)=j
            else
               s%notes(j)%stop=max(ms,s%notes(j)%at+1);s%notes(j)%fall=pulse_time
            endif
         case(11)
            select case(a)
            case(7)
               vol(ch)=b
            case(10)
               pan(ch)=nint(b*31./127)
            case(64)
               pedal(ch)=b/64
               if(pedal(ch)==0)then
                  do while(defer(ch)/=0)
                     j=defer(ch);s%notes(j)%stop=max(ms,s%notes(j)%at+1);s%notes(j)%fall=pulse_time;defer(ch)=s%notes(j)%link
                  enddo
               endif
            case default
               s%missed=s%missed+1
            end select
         case(12)
            pg(ch)=a
         case(14)
            s%bends=s%bends+1
         case default
            s%missed=s%missed+1
         end select
       end associate
    enddo
    s%duration=ms;s%stop_time=pulse_time
    do i=1,s%n
       if(s%notes(i)%stop/=0)cycle
       s%notes(i)%fall=pulse_time
       s%notes(i)%stop=max(ms,s%notes(i)%at+1);s%repairs=s%repairs+1
    enddo
    msg=''
  contains
    integer function byte()
      byte=0
      if(pos>last)then
         ok=.false.;return
      endif
      byte=ichar(data(pos:pos));pos=pos+1
    end function
    integer function word()
      word=byte()*256;word=word+byte()
    end function
    integer function chunk_size()
      chunk_size=word();z=word()
      if(chunk_size>64)then
         ok=.false.;chunk_size=0;return
      endif
      chunk_size=65536*chunk_size+z
    end function
    integer function vlq()
      integer v,l
      vlq=0
      do l=1,4
         v=byte();vlq=vlq*128+mod(v,128)
         if(v<128)return
      enddo
      ok=.false.
    end function
  end subroutine
  function lane_chip(s,opt,c,j) result(p)
    type(transcription),intent(in)::s
    type(choices_music),intent(in)::opt
    type(estimate),intent(in)::c
    integer j
    type(chip) p
    associate(m=>s%desk(c%seat(j)))
      p=m%sound;p%id=3*j;p%k=g_voice
      call set_knob(p,3,merge(3,2,opt%strip))
      call set_knob(p,8,knob(p,8)+c%pan(j)-m%pan)
    end associate
  end function
  ! Compare integer time numerators. Candidates have the same PPQ and speed.
  ! Stock can break a fidelity tie, never buy permission to move an attack.
  logical function prefer_grid(x,y,mode)
    type(estimate),intent(in) :: x,y
    integer,intent(in) :: mode
    integer(8) a(10),b(10)
    integer i
    a=rank_grid(x);b=rank_grid(y)
    prefer_grid=.false.
    do i=1,size(a)
       if(a(i)==b(i))cycle
       prefer_grid=a(i)<b(i);return
    enddo
  contains
    function rank_grid(g) result(r)
      type(estimate),intent(in) :: g
      integer(8) r(10)
      r=[int(max(0,g%peak-voice_limit),8),0_8,g%errors(1),g%errors(2),int(g%collapsed,8),&
           g%errors(3),g%errors(4),g%slip,int(g%bytes,8),int(g%period,8)]
      if(mode==clock_economy)r(2)=g%bytes
      if(mode==clock_precision)r(9)=g%period
    end function
  end function

  ! Size each real layout without punching candidate stock. The only
  ! matrix allocated is the selected contact sheet. Group the free-list
  ! search by strip so sparse parts do not scan unrelated instruments.
  subroutine plan_grid(s,opt,c,onset,off,next,source_lane)
    type(transcription),intent(in) :: s
    type(choices_music),intent(in) :: opt
    type(estimate),intent(out) :: c
    integer,intent(out) :: onset(:),off(:),next(:),source_lane(:)
    type(estimate) trial
    integer,allocatable :: first(:),selected(:)
    integer stat,i,n,lo,hi,p,best,rejected
    integer(8) unit
    character(60) reason
    if(opt%speed<25.or.opt%speed>300.or.opt%timing<clock_auto.or.opt%timing>clock_manual)then
       c%issue='CHECK TIMING AND SPEED';return
    endif
    lo=2;hi=clock_max
    if(opt%timing==clock_manual)then
       if(opt%period<2.or.opt%period>clock_max)then
          c%issue='CHECK CLOCK AND SPEED';return
       endif
       lo=opt%period;hi=lo
    endif
    allocate(first(s%seats),selected(s%n),stat=stat)
    if(stat/=0)then
       c%issue='NOT ENOUGH MEMORY FOR TIMING';return
    endif
    n=0
    do i=1,s%n
       associate(d=>s%notes(i))
         if(opt%part>0.and.d%part/=opt%part)cycle
         if(opt%channel>0.and.d%channel/=opt%channel)cycle
         if(d%vel==0.or..not.s%desk(d%seat)%enabled)cycle
         n=n+1;selected(n)=i
       end associate
    enddo
    if(n==0)then
       c%issue='NO SOUNDING NOTES IN THIS SELECTION';return
    endif
    unit=int(max(1,s%ppq),8)*opt%speed
    best=0;rejected=0
    do p=lo,hi
       call measure(p,trial)
       if(trial%issue/='')then
          reason=trial%issue;rejected=rejected+1;cycle
       endif
       if(best==0.or.prefer_grid(trial,c,opt%timing))then
          best=p;c=trial
       endif
    enddo
    if(best==0)then
       c%issue=reason;return
    endif
    ! Recreate the winning lane links if the last trial overwrote them.
    if(best/=hi)call measure(best,c)
    c%limited=rejected
  contains
    subroutine measure(period,g)
      integer,intent(in) :: period
      type(estimate),intent(out) :: g
      integer finish(rows_max),sibling(rows_max),h,j,k,v,a,b,u,previous,key,pass,blank
      integer(8) step,up,down,last_time,da,db,total,den
      real(8) scale
      g%period=period;g%n=n
      step=1000_8*unit*period
      scale=6.d0/(period*opt%speed)
      blank=merge(1,0,opt%strip)
      source_lane=0;first=0;finish=0;sibling=0
      last_time=-1;previous=0;total=0
      do h=1,n
         k=selected(h)
         associate(d=>s%notes(k))
            v=d%seat
            up=d%rise*6;down=d%fall*6
            if(up<0)up=6000_8*d%at*max(1,s%ppq)
            if(down<0)down=6000_8*d%stop*max(1,s%ppq)
            if(opt%timing==clock_manual)then
               a=nint(d%at*scale)+1;u=nint(d%stop*scale)+1
            else
               a=int((up+step/2)/step)+1;u=int((down+step/2)/step)+1
            endif
            b=max(a+1,u)
            if(u<=a)g%stretched=g%stretched+1
            if(previous==a.and.last_time/=up)g%collapsed=g%collapsed+1
            previous=a;last_time=up
            da=abs((a-1)*step-up);db=abs((b-1)*step-down)
            g%errors(1)=g%errors(1)+da;g%errors(2)=max(g%errors(2),da)
            g%errors(3)=g%errors(3)+db;g%errors(4)=max(g%errors(4),db)
            if(da+db>0)g%moved=g%moved+1
            total=max(total,down)
            key=d%key+opt%transpose+s%desk(v)%offset
            if(key<0.or.key>127)g%clamped=g%clamped+1
            g%lo=min(g%lo,d%key);g%hi=max(g%hi,d%key)
            j=first(v);pass=0
            do while(j/=0)
               if(g%pan(j)==d%pan.and.finish(j)+blank<=a)exit
               pass=j;j=sibling(j)
            enddo
            if(j==0)then
               j=g%lanes+1
               if(j>rows_max)then
                  g%issue='OVER 256 READERS / CHOOSE A TRACK OR CHANNEL';return
               endif
               if(pass==0)then
                  first(v)=j
               else
                  sibling(pass)=j
               endif
               g%lanes=j;g%seat(j)=v;g%model(j)=knob(s%desk(v)%sound,1)+1
               g%channel(j)=d%channel;g%pan(j)=d%pan
            endif
            next(k)=source_lane(j);source_lane(j)=k
            onset(k)=a;off(k)=b;finish(j)=b;g%width=max(g%width,b-1)
            if(g%lanes>g%peak)g%peak=max(g%peak,count(finish(:g%lanes)>a))
         end associate
      enddo
      if(n==s%n)then
         total=max(total,6*s%stop_time)
         if(s%stop_time<0)total=max(total,6000_8*s%duration*max(1,s%ppq))
         if(opt%timing==clock_manual)then
            g%width=max(g%width,nint(s%duration*scale))
         else
            g%width=max(g%width,int((total+step/2)/step))
         endif
      endif
      if(.not.opt%strip)g%pad=modulo(-g%width,80)
      g%width=g%width+g%pad
      if(opt%cycle)g%slip=abs(g%width*step-total)
      den=6*unit
      g%worst_us=int((100*g%errors(2)+den/2)/den)
      den=den*n
      g%mean_us=int((100*g%errors(1)+den/2)/den)
      g%release_us=int((100*g%errors(3)+den/2)/den)
      g%devices=1+3*g%lanes;g%cables=merge(10,14,opt%strip)*g%lanes
      g%breadth=20+21*min(3,(g%lanes-1)/4)
      g%height=1+min(3,mod(g%lanes-1,16))*3+14*((g%lanes-1)/16)
      if(g%width>merge(max_roll,80*max_pile,opt%strip).or.&
           int(g%width,8)*g%lanes*merge(1,2,opt%strip)>11000000)then
         g%issue='STOCK LIMIT 11 MB / TRY ECONOMY OR FEWER PARTS';return
      endif
      g%bytes=g%width*g%lanes*merge(1,2,opt%strip)
    end subroutine
  end subroutine

  subroutine compile_smf(s,opt,c,result_bay,columns)
    type(transcription),intent(in)::s
    type(choices_music) opt
    type(estimate),intent(out)::c
    type(layout),optional,intent(out)::result_bay
    integer(2),allocatable,optional,intent(out)::columns(:,:)
    type(chip) voice
    integer source_lane(rows_max),i,j,k,key,stat,prev_bit
    integer,allocatable::punches(:),next(:),onset(:),off(:)
    character(24) desc
    allocate(next(s%n),onset(s%n),off(s%n),stat=stat)
    if(stat/=0)then
       c%issue='NOT ENOUGH MEMORY';return
    endif
    call plan_grid(s,opt,c,onset,off,next,source_lane)
    if(c%issue/='')return
    if(.not.present(result_bay).and..not.present(columns))return
    allocate(punches(c%width),stat=stat)
    if(stat/=0)then
       c%issue='NOT ENOUGH MEMORY FOR PAPER';return
    endif
    if(present(columns))then
       allocate(columns(c%lanes,c%width),stat=stat)
       if(stat/=0)then
          c%issue='NOT ENOUGH MEMORY FOR THE PREVIEW';return
       endif
    endif
    if(present(result_bay))call score_start(result_bay,'MIDI WORKS',c%period,c%lanes)
    do j=1,c%lanes
       punches=0;i=source_lane(j);prev_bit=0
       do while(i/=0)
          key=min(127,max(0,s%notes(i)%key+opt%transpose+s%desk(c%seat(j))%offset))
          k=1+(onset(i)-1)*234/c%width
          c%attacks(k)=c%attacks(k)+1
          punches(onset(i):off(i)-1)=code_for(key,s%notes(i)%vel,prev_bit)
          prev_bit=1-prev_bit;i=next(i)
       enddo
       if(opt%strip)punches=iand(punches,255)
       if(present(columns))columns(j,:)=int(punches,2)
       if(.not.present(result_bay))cycle
       desc='T'//num(s%desk(c%seat(j))%track)//' CH'//num(c%channel(j))//' '//voice_name(c%model(j))
       call punch_line(result_bay,j,punches,c%model(j),merge(3,2,opt%strip),60,c%pan(j),opt%cycle,opt%strip,desc)
       voice=lane_chip(s,opt,c,j)
       associate(p=>result_bay%wiring%c(result_bay%wiring%n-1))
         p%arg=voice%arg;p%duty=voice%duty;p%initial=voice%initial
       end associate
    enddo
    if(.not.present(result_bay))return
    if(.not.safe_layout(result_bay))c%issue='MACHINE EXCEEDS LOCAL BUDGET'
  end subroutine
end module
