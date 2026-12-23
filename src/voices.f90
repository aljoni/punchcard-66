! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! Softmiga is the internal codename. File formats use numeric fields only.
! A rack is a bank of independent envelopes. Only the current 12 terminal
! levels ever enter this module. All pitch and gate decoding is here.
module voices
  use logic
  implicit none
  private
  integer,parameter,public :: rate_hz=48000,block_n=800,voice_limit=128
  integer,parameter :: tail_limit=48
  real,parameter :: tau=6.28318530718
  real,save :: wave(0:4096)
  logical,save :: primed=.false.
  type voice
     integer :: slot=0,note=0,key=0,mark=0,shape=0,age=0,rise=0,seed=1
     real :: ph=0,ph2=0,inc=0,width=0,spread=0,env=0,dec=0,sus=0,rel=0,vib=0
     real :: gain(2)=0,low=0,bright=0,old=0,echo=0,room=0
     logical :: gated=.false.,met=.false.,clear=.false.
     integer :: patch=0,source=0,last_duty=0,curve=0
     real :: volume=0,aim(2)=0,level=0,dc=0,pole=0
  end type
  type,public :: console_bus
     type(voice) :: v(voice_limit+tail_limit)
     integer :: head=0,active=0,over=0,epoch=-1,starts=0,wet=0
     real :: pad=1,pre_peak=0
     integer :: clip_hold=0
     real :: delay(2,14400)=0,air(2,3251)=0,peak(2)=0
  end type
  public :: orchestra,play_contacts,midihz,release_bus,gate_info,render_bus,empty_bus
contains
  real function midihz(note)
    integer note
    midihz=440.*2.**((note-69)/12.)
  end function
  subroutine empty_bus(bus)
    type(console_bus) bus
    bus%v=voice();bus%head=0;bus%active=0;bus%over=0;bus%epoch=-1
    bus%pad=1;bus%pre_peak=0;bus%clip_hold=0
    bus%delay=0;bus%air=0;bus%peak=0;bus%starts=0;bus%wet=0
  end subroutine
  subroutine release_bus(bus)
    type(console_bus) bus
    bus%v%gated=.false.
    bus%v%rel=min(bus%v%rel,0.994)
  end subroutine
  subroutine gate_info(p,mask,lane,note,velocity,tag)
    type(chip),intent(in)::p
    integer mask,lane,note,tag,root_key,mode
    real velocity
    integer,parameter:: steps(12)=[0,2,4,5,7,9,11,12,14,16,17,19]
    mode=knob(p,3);root_key=knob(p,2)
    note=-1;velocity=1;tag=0
    if(mode>=2)then
       if(lane/=1.or..not.btest(mask,7))return
       note=ibits(mask,0,7)+root_key-60
       if(mode==2)then
          velocity=(1.+ibits(mask,8,3))/8.
          tag=ibits(mask,11,1)
       endif
    else if(btest(mask,lane-1))then
       note=root_key+merge(lane-1,steps(lane),mode==0)
    endif
    if(note>127)note=-1
  end subroutine
  subroutine attack(v,p,key,note,vel,mark)
    type(voice) v
    type(chip),intent(in)::p
    integer key,note,mark
    real vel
    v=voice()
    v%slot=p%id;v%note=note;v%key=key;v%mark=mark
    v%gated=.true.;v%met=.true.;v%shape=knob(p,4)
    v%inc=midihz(note)/rate_hz
    v%seed=mod(mod(p%id,65535)+37*note,65535)+1
    v%bright=.025+.90*(knob(p,5)/15.)**2
    v%spread=knob(p,6)*.00061
    v%patch=p%arg;v%curve=iand(p%initial,patch_mask);v%clear=btest(p%initial,clear_bit)
    v%volume=vel
    if(v%clear)v%volume=vel*(.70+.30*vel)
    call aim_gain(v,p)
    v%gain=v%aim
    v%echo=knob(p,9)*.037;v%vib=knob(p,10)*.00091
    v%width=(knob(p,11)+1)/32.
    v%room=knob(p,12)*.022
    v%rise=40+knob(p,13)**2*35
    v%dec=exp(-1./(125.+knob(p,14)**2*25.))
    v%sus=knob(p,15)/31.
    v%rel=exp(-1./(175.+knob(p,16)**2*17.))
  end subroutine
  subroutine aim_gain(v,p)
    type(voice) v
    type(chip),intent(in)::p
    real pan
    pan=knob(p,8)*tau/124
    v%aim=[cos(pan),sin(pan)]*(.018*knob(p,7)*v%volume)
    if(master_step(p)/=31)v%aim=v%aim*(master_step(p)/31.)
    v%last_duty=p%duty
    v%source=master_step(p)
  end subroutine
  ! Stable device and terminal order determines admission. A tail may
  ! decay under a fresh attack, even for a retrigger of the same pitch.
  subroutine play_contacts(bus,p,mask)
    type(console_bus) bus
    type(chip),intent(in)::p
    integer mask,lane,note,mark,i,j
    real vel
    if(mask==0)return
    do lane=1,merge(1,12,knob(p,3)>=2)
       call gate_info(p,mask,lane,note,vel,mark)
       if(note<0)cycle
       if(bus%active>=voice_limit)then
          bus%over=bus%over+1;cycle
       endif
       bus%active=bus%active+1
       j=0
       do i=1,size(bus%v)
          associate(v=>bus%v(i))
            if(v%slot==0)then
               if(j==0)j=i
            else if(v%gated.and.v%slot==p%id.and.v%key==lane.and.v%note==note.and.v%mark==mark)then
               if(v%patch/=p%arg.or.v%curve/=iand(p%initial,patch_mask).or.&
                    (v%clear.neqv.btest(p%initial,clear_bit)).or.shiftr(v%last_duty-1,10)/=shiftr(p%duty-1,10))then
                  v%rel=min(v%rel,.994);v%gated=.false.;cycle
               endif
               if(v%last_duty/=p%duty.or.v%source/=master_step(p))call aim_gain(v,p)
               v%met=.true.;exit
            endif
          end associate
       enddo
       if(i<=size(bus%v))cycle
       if(j==0)j=minloc(bus%v%env,dim=1,mask=.not.bus%v%met)
       if(j==0)cycle
       call attack(bus%v(j),p,lane,note,vel,mark)
       bus%starts=mod(bus%starts,100000000)+1
    enddo
  end subroutine
  real function sin_table(t) result(y)
    real,intent(in)::t
    real s
    integer j
    s=4096*(t-floor(t));j=min(int(s),4095)
    y=wave(j)+(s-j)*(wave(j+1)-wave(j))
  end function
  ! Polynomial edge correction for discontinuous oscillators.
  real function step_fix(t,dt) result(y)
    real t,dt
    y=0
    if(t<dt)y=-(1.-t/dt)**2
    if(t>1.-dt)y=(1.+(t-1.)/dt)**2
  end function
  subroutine voice_block(v,buf,send,space)
    type(voice) v
    real buf(2,block_n),send(2,block_n),space(2,block_n)
    real p,q,f,y,d,lfo,noise1,t,st(2),phase2,tone,carry(2),high,guard
    integer j
    v%level=0
    if(.not.v%met)v%gated=.false.
    carry=(v%aim-v%gain)/block_n
    guard=max(0.,min(1.,(0.49-3.*v%inc)/.12))
    do j=1,block_n
       v%age=min(100000000,v%age+1)
       if(.not.v%gated)then
          v%env=v%env*v%rel
          if(v%env<.00003)then
             v%slot=0;return
          endif
       else if(v%age<=v%rise)then
          v%env=real(v%age)/v%rise
       else
          v%env=v%sus+(v%env-v%sus)*v%dec
       endif
       p=v%ph;q=v%ph2;t=min(v%age,96000)/48000.
       lfo=sin_table(mod(v%age,9600)/9600.)
       ! Bowed notes settle into vibrato rather than wobbling on attack.
       if(v%shape==6)lfo=lfo*max(0.,min(1.,(t-.06)*5.))
       f=v%inc*(1.+v%vib*lfo)
       if(v%shape>=7)then
          v%seed=mod(25173*v%seed+13849,65536)
          noise1=v%seed/32768.-1.
       endif
       select case(v%shape)
       case(0)
          tone=1.
          if(v%clear)tone=max(0.,min(1.,(.49-2.*f)/.12))
          y=.88*sin_table(p)+.12*tone*sin_table(2*q)
       case(1)
          y=1.-4.*abs(p-.5)
       case(2)
          d=p-v%width
          if(d<0)d=d+1.
          y=merge(1.,-1.,p<v%width)+step_fix(p,f)-step_fix(d,f)+1.-2*v%width
          y=.68*y
       case(3)
          y=2*p-1.-step_fix(p,f)
       case(4)
          if(v%clear)then
             y=.59*sin_table(p)+.27*max(0.,min(1.,(.49-2.*f)/.12))*sin_table(2*q)+.14*guard*sin_table(3*p)
          else
             y=.59*sin_table(p)+.27*sin_table(2*q)+.14*sin_table(3*p)
          endif
       case(5)
          tone=.018+.18*v%width*2*exp(-6*t)
          if(v%clear)tone=tone*guard
          y=.84*sin_table(p+tone*sin_table(2*q))+.16*sin_table(q)
       case(6)
          phase2=f
          if(v%clear)phase2=f*(1.+v%spread)
          y=.44*(p+q-1.-.5*(step_fix(p,f)+step_fix(q,phase2)))+.6*sin_table(q)
       case(7)
          y=(noise1-v%old)*.58;v%old=noise1
       case(8)
          f=(48.+119.*exp(-48*t))/48000.
          y=sin_table(p)+.10*noise1*exp(-360*t)
       case(9)
          y=.8*noise1+.45*sin_table(p)*exp(-32*t)
          f=.004
       end select
       v%ph=p+f;v%ph2=q+f*(1.+v%spread)
       if(v%ph>=1)v%ph=v%ph-1.
       if(v%ph2>=1)v%ph2=v%ph2-1.
       v%low=v%low+v%bright*(y-v%low)
       tone=v%low
       if(v%clear)then
          ! One-pole subsonic cut. Preserve the click of a drum attack.
          high=tone-v%dc+.9969*v%pole
          v%dc=tone;v%pole=high;tone=high
       endif
       v%gain=v%gain+carry
       st=v%gain*v%env*tone
       v%level=max(v%level,abs(st(1)),abs(st(2)))
       buf(:,j)=buf(:,j)+st
       send(:,j)=send(:,j)+v%echo*st
       space(:,j)=space(:,j)+v%room*st
    enddo
    v%gain=v%aim
  end subroutine
  subroutine render_bus(bus,buf)
    type(console_bus) bus
    real buf(2,block_n),send(2,block_n),space(2,block_n),a(2),b(2)
    integer i,j,h,l,r
    real ceiling
    logical clean
    if(.not.primed)then
       do i=0,4096
          wave(i)=sin(i*tau/4096.)
       enddo
       primed=.true.
    endif
    buf=0;bus%peak=0;bus%pre_peak=0;bus%clip_hold=max(0,bus%clip_hold-1)
    clean=any(bus%v%clear.and.bus%v%slot/=0)
    if(any(bus%v%slot/=0))bus%wet=240
    if(bus%wet==0)return
    bus%wet=bus%wet-1
    send=0;space=0
    do i=1,size(bus%v)
       if(bus%v(i)%clear.and..not.bus%v(i)%met.and.bus%active>=12) &
            bus%v(i)%rel=min(bus%v(i)%rel,.99944)
       if(bus%v(i)%slot/=0)call voice_block(bus%v(i),buf,send,space)
    enddo
    do j=1,block_n
       h=1+mod(bus%head,14400);l=1+mod(bus%head,3251);r=1+mod(bus%head,2621)
       bus%head=mod(bus%head+1,1000000000)
       a=bus%delay(:,h);b=[bus%air(1,l),bus%air(2,r)]
       bus%delay(:,h)=send(:,j)+.29*a(2:1:-1)
       bus%air(1,l)=space(1,j)+.43*(b(2)-b(1))
       bus%air(2,r)=space(2,j)+.43*(b(1)+b(2))
       buf(:,j)=buf(:,j)+a+b
       bus%peak=max(bus%peak,abs(buf(:,j)))
    enddo
    bus%pre_peak=maxval(bus%peak)
    if(bus%pre_peak>=1.)bus%clip_hold=30
    ! One shared stereo gain. Never turn quiet passages up. Ramp out
    ! of attenuation slowly to keep the centre image and release tails.
    if(clean.or.bus%pad<1.)then
       ceiling=1.
       if(clean)ceiling=min(1.,.88/max(.001,bus%pre_peak))
       bus%pad=min(ceiling,bus%pad+.016)
       buf=buf*bus%pad;bus%peak=bus%peak*bus%pad
    endif
  end subroutine
  subroutine orchestra(bus,buf,enabled,solo,muted)
    type(console_bus) bus
    real buf(2,block_n)
    logical enabled
    integer,optional::solo,muted
    integer i,j
    logical isolated
    if(bus%epoch/=rack_epoch)then
       call release_bus(bus);bus%epoch=rack_epoch
    endif
    bus%v%met=.false.;bus%active=0;bus%over=0
    if(enabled.and.allocated(wiring_map%instruments))then
       isolated=any(btest(rack%c(wiring_map%instruments)%initial,solo_bit))
       do j=1,size(wiring_map%instruments)
          i=wiring_map%instruments(j)
          if(btest(rack%c(i)%initial,mute_bit))cycle
          if(isolated.and..not.btest(rack%c(i)%initial,solo_bit))cycle
          if(present(solo))then
             if(solo>0.and.i/=solo)cycle
          endif
          if(present(muted))then
             if(muted==i)cycle
          endif
          call play_contacts(bus,rack%c(i),int(ibits(bits(i),0,12)))
       enddo
    endif
    call render_bus(bus,buf)
  end subroutine
end module
