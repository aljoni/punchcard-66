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
     logical :: gated=.false.,met=.false.
  end type
  type,public :: console_bus
     type(voice) :: v(voice_limit+tail_limit)
     integer :: head=0,active=0,over=0,epoch=-1,starts=0,wet=0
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
    real vel,pan
    v=voice()
    v%slot=p%id;v%note=note;v%key=key;v%mark=mark
    v%gated=.true.;v%met=.true.;v%shape=knob(p,4)
    v%inc=midihz(note)/rate_hz
    v%seed=mod(mod(p%id,65535)+37*note,65535)+1
    v%bright=.025+.90*(knob(p,5)/15.)**2
    v%spread=knob(p,6)*.00061
    pan=knob(p,8)*tau/124
    v%gain=[cos(pan),sin(pan)]*(.018*knob(p,7)*vel)
    v%echo=knob(p,9)*.037;v%vib=knob(p,10)*.00091
    v%width=(knob(p,11)+1)/32.
    v%room=knob(p,12)*.022
    v%rise=40+knob(p,13)**2*35
    v%dec=exp(-1./(125.+knob(p,14)**2*25.))
    v%sus=knob(p,15)/31.
    v%rel=exp(-1./(175.+knob(p,16)**2*17.))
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
    real p,q,f,y,d,lfo,noise1,t,st(2)
    integer j
    if(.not.v%met)v%gated=.false.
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
          y=.88*sin_table(p)+.12*sin_table(2*q)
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
          y=.59*sin_table(p)+.27*sin_table(2*q)+.14*sin_table(3*p)
       case(5)
          y=.84*sin_table(p+(.018+.18*v%width*2*exp(-6*t))*sin_table(2*q))+.16*sin_table(q)
       case(6)
          y=.44*(p+q-1.-.5*(step_fix(p,f)+step_fix(q,f)))+.6*sin_table(q)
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
       st=v%gain*v%env*v%low
       buf(:,j)=buf(:,j)+st
       send(:,j)=send(:,j)+v%echo*st
       space(:,j)=space(:,j)+v%room*st
    enddo
  end subroutine
  subroutine render_bus(bus,buf)
    type(console_bus) bus
    real buf(2,block_n),send(2,block_n),space(2,block_n),a(2),b(2)
    integer i,j,h,l,r
    if(.not.primed)then
       do i=0,4096
          wave(i)=sin(i*tau/4096.)
       enddo
       primed=.true.
    endif
    buf=0;bus%peak=0
    if(any(bus%v%slot/=0))bus%wet=240
    if(bus%wet==0)return
    bus%wet=bus%wet-1
    send=0;space=0
    do i=1,size(bus%v)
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
  end subroutine
  subroutine orchestra(bus,buf,enabled,solo,muted)
    type(console_bus) bus
    real buf(2,block_n)
    logical enabled
    integer,optional::solo,muted
    integer i,j
    if(bus%epoch/=rack_epoch)then
       call release_bus(bus);bus%epoch=rack_epoch
    endif
    bus%v%met=.false.;bus%active=0;bus%over=0
    if(enabled.and.allocated(wiring_map%instruments))then
       do j=1,size(wiring_map%instruments)
          i=wiring_map%instruments(j)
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
