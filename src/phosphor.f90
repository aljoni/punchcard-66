! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! Light transport at artwork resolution, response in display time and
! glass at the final sample pitch. No dependency on the game or its clock.
module phosphor
  use monitors
  use scanlines
  use glass,only:sw,sh,pic
  implicit none
  private
  public :: fx_prepare,fx_process,fx_pixels,fx_release,fx_pointer,fx_bytes,fx_history,fx_spill,fx_lit
  public :: fx_mono
  public :: fx_timing,fx_cost,fx_active,fx_bend,fx_reseed
  integer,allocatable,target :: fx_pixels(:,:)
  integer,allocatable :: address(:,:),gain(:,:),lit(:),softened(:)
  real,allocatable :: store(:,:),light(:,:,:),scratch(:,:,:)
  integer :: k(24),gw,gh,ow=0,oh=0,iw=0,ih=0,x0,y0,srcw,srch,last_epoch=-1
  integer :: previous(24)=-1,gamma_lut(0:255,3),colour(3,0:255)
  integer(8) :: last_ns=0,fx_bytes=0,fx_history=0,fx_cost(4)=0
  real :: fx_bend=0,frame_dt
  integer(8) :: frame_ns
  logical :: fx_mono=.false.
  logical :: fx_reseed=.true.,fx_lit=.false.,fx_active=.false.,fx_timing=.false.,patch=.false.
  integer,parameter :: pad=12
contains
  subroutine fx_release(reuse)
    logical,optional :: reuse
    if(.not.present(reuse))call finish_rows
    if(allocated(fx_pixels))deallocate(fx_pixels)
    if(allocated(address))deallocate(address)
    if(allocated(gain))deallocate(gain)
    if(allocated(lit))deallocate(lit)
    if(allocated(softened))deallocate(softened)
    if(allocated(store))deallocate(store)
    if(allocated(light))deallocate(light)
    if(allocated(scratch))deallocate(scratch)
    fx_bytes=0;fx_history=0;fx_reseed=.true.;fx_active=.false.;fx_lit=.false.
    fx_mono=.false.
    fx_bend=0;ow=0;oh=0;last_ns=0
  end subroutine
  subroutine fx_prepare(card,w,h,preview,ok,budget)
    type(monitor_card),intent(in)::card
    integer,intent(in)::w,h
    logical,intent(in)::preview
    logical,intent(out)::ok
    integer(8),optional,intent(in)::budget
    integer s,n
    integer(8) limit,cost,hist
    logical persist,blur,beam
    ok=.true.
    if(card%slot==1)then
       if(fx_active)call fx_release
       return
    endif
    k=knobs(card)
    if(fx_active.and.ow==w.and.oh==h.and.sw==iw.and.sh==ih.and.all(k==previous)&
       .and.(patch.eqv.preview).and..not.present(budget))return
    call fx_release(.true.)
    limit=384_8*1024*1024
    if(present(budget))limit=min(limit,budget)
    ok=.false.
    if(min(w,h,sw,sh)<=0.or.max(w,h,sw,sh)>4096)return
    if(preview.and.(sw<lab_x+lab_w.or.sh<lab_y+lab_h))return
    patch=preview;ow=w;oh=h;iw=sw;ih=sh
    x0=merge(lab_x,0,patch);y0=merge(lab_y,0,patch)
    srcw=merge(lab_w,iw,patch);srch=merge(lab_h,ih,patch)
    n=srcw*srch
    gw=(srcw+3)/4+2*pad;gh=(srch+3)/4+2*pad
    persist=any(k(19:21)>0);blur=k(7)>0;beam=any(k(10:12)/=[0,0,2])
    hist=merge(12_8*n,0_8,persist)
    cost=hist+12_8*w*h+4_8*n+merge(4_8*n,0_8,beam)+merge(24_8*gw*gh,0_8,blur)
    if(cost>limit)return
    allocate(fx_pixels(0:w-1,0:h-1),address(0:w-1,0:h-1),gain(0:w-1,0:h-1),lit(0:n-1),stat=s)
    if(s==0.and.persist)allocate(store(3,0:n-1),stat=s)
    if(s==0.and.beam)allocate(softened(0:n-1),stat=s)
    if(s==0.and.blur)allocate(light(3,0:gw-1,0:gh-1),scratch(3,0:gw-1,0:gh-1),stat=s)
    if(s/=0)then
       call fx_release;return
    endif
    fx_mono=any(k(1)==[3,4,5,7,8])
    fx_lit=blur;fx_bytes=cost;fx_history=hist;previous=k
    call calibration
    fx_bend=.0035*k(22)*min(1.,max(0.,min(real(ow)/iw,real(oh)/ih)-1.))
    call scan_rows(faceplate)
    if(blur)light=0
    ok=.true.;fx_active=.true.
  end subroutine
  subroutine calibration
    integer i
    real a,d,t,lo(3),hi(3),s(3)
    d=(k(5)-5)*.025
    s=[1.+d,1.,1.-d]*(.6+.08*k(2))
    select case(k(1))
    case(3)
       lo=[2,12,7];hi=[125,255,157]
    case(4)
       lo=[14,7,2];hi=[255,191,67]
    case(5)
       lo=[186,198,135];hi=[36,52,39]
    case(7)
       lo=[22,4,7];hi=[255,135,55]
    case(8)
       lo=[4,19,31];hi=[96,255,235]
    case default
       lo=0;hi=255
    end select
    do i=0,255
       a=i/255.
       gamma_lut(i,:)=max(0,min(255,nint(s*255.*a**(1.+.076*(5-k(4)))+2*k(3))))
       t=max(0.,min(1.,(i-19)/216.))
       if(k(1)==5)t=nint(7*t)/7.
       colour(:,i)=nint(lo+(hi-lo)*t)
       if(k(1)==3.or.k(1)==8)then
          colour(1,i)=nint(lo(1)+(hi(1)-lo(1))*t**2)
          colour(2,i)=nint(lo(2)+(hi(2)-lo(2))*sqrt(t)*(.5+.5*t))
       endif
       if(k(1)==4.or.k(1)==7)then
          colour(1,i)=nint(lo(1)+(hi(1)-lo(1))*min(1.,t*1.42))
          colour(2:,i)=nint(lo(2:)+(hi(2:)-lo(2:))*t**1.4)
       endif
    enddo
  end subroutine
  ! Same output-to-art transform for interactive hit tests and raster lookup.
  subroutine fx_pointer(x,y)
    real,intent(inout)::x,y
    real a,b,r
    if(fx_bend<=0.or.patch.or..not.fx_active)return
    a=2*x/iw-1;b=2*y/ih-1;r=1+fx_bend*(a*a+b*b)
    x=(1+a*r)*iw*.5;y=(1+b*r)*ih*.5
  end subroutine
  recursive subroutine faceplate(band,bands)
    integer,intent(in)::band,bands
    integer x,y,u,v,idx,f(3),p
    real px,py,dx,dy,sx,sy,r,a,b,tx,ty,level,mask,grid,rows,wave,shade,rounding,hs,vs,g(3),z
    real,parameter :: pi=3.14159265
    hs=real(ow)/iw;vs=real(oh)/ih
    z=min(1.,max(0.,min(hs,vs)-1.))
    mask=k(16)*.029*z
    grid=.045*k(17)*z
    if(k(1)==5)grid=.65*grid
    if(k(1)==7)grid=1.3*grid
    rounding=.01*k(23)
    do y=band*oh/bands,(band+1)*oh/bands-1
       py=(y+.5)/vs-y0;dy=py/srch*2-1
       ! Sample the sweep on physical rows. Fade at the sampling limit.
       rows=max(2.,vs)*k(14)
       wave=cos((y+.5)*2*pi/rows+pi/rows)
       a=max(0.,.5+.5*wave)**(.55+.12*k(15))
       level=1.-k(13)*.062*(a-.25)*min(1.,max(0.,vs*k(14)-1.))
       ty=abs(modulo(py,1.)-.5)
       do x=0,ow-1
          px=(x+.5)/hs-x0;dx=px/srcw*2-1
          address(x,y)=-1;gain(x,y)=0
          if(px<0.or.px>=srcw.or.py<0.or.py>=srch)cycle
          r=dx*dx+dy*dy
          sx=px+dx*srcw*.5*fx_bend*r;sy=py+dy*srch*.5*fx_bend*r
          address(x,y)=-2
          if(sx<0.or.sx>=srcw.or.sy<0.or.sy>=srch)cycle
          u=int(sx);v=int(sy);idx=v*srcw+u
          shade=level*(1.-.029*k(18)*r*r*.55)
          if(k(1)==5.or.k(1)==6)shade=1.-.016*k(18)*(.55*r+.5*dy+.25*dx)
          if(rounding>0)then
             a=max(0.,1.-min(sx,srcw-sx)/(srch*rounding))
             b=max(0.,1.-min(sy,srch-sy)/(srch*rounding))
             shade=shade*min(1.,max(0.,(1.-a*a-b*b)*8.))
          endif
          if(grid>0)then
             tx=abs(modulo(px,1.)-.5)
             ! Cell edges follow the physical pitch, including half pitches.
             a=max(0.,1.-(1.-modulo(px,1.))*hs)
             b=max(0.,1.-(1.-modulo(py,1.))*vs)
             if(min(hs,vs)>2.4)then
                a=max(0.,1.-(.5-tx)*hs);b=max(0.,1.-(.5-ty)*vs)
             endif
             shade=shade*(1.-grid*max(a,b))
             if(k(1)==5)shade=shade+.065*grid
          endif
          if(k(1)==8)shade=shade*(.98+.02*cos(.14*px+.06*py))
          g=shade
          if(mask>0)then
             p=1+mod(x+merge(mod(y/2,2),0,k(1)==2),3)
             g=shade*(1.-mask*.48);g(p)=shade*(1.+mask)
          endif
          f=min(511,max(0,nint(256*g)))
          gain(x,y)=ishft(f(1),18)+ishft(f(2),9)+f(3)
          address(x,y)=idx
       enddo
    enddo
  end subroutine
  recursive pure integer function pack3(c)
    integer,intent(in)::c(3)
    pack3=ishft(c(1),16)+ishft(c(2),8)+c(3)
  end function
  recursive pure function rgb(c) result(f)
    integer,intent(in)::c
    integer f(3)
    f=[ibits(c,16,8),ibits(c,8,8),iand(c,255)]
  end function
  ! Sparse emitters can cross a viewport edge. Splat to four bins to
  ! avoid jumps as a lamp moves through the four-pixel reduction grid.
  subroutine fx_spill(x,y,c,amount)
    integer,intent(in)::x,y,c,amount
    integer u,v,i,j
    real dx,dy
    if(.not.fx_lit.or.patch)return
    if(x< -32.or.y< -32.or.x>=srcw+32.or.y>=srch+32)return
    u=pad+floor(x*.25);v=pad+floor(y*.25)
    dx=modulo(x,4)*.25;dy=modulo(y,4)*.25
    do j=0,1
       do i=0,1
          light(:,u+i,v+j)=light(:,u+i,v+j)+real(rgb(c))*amount*merge(dx,1-dx,i==1)*merge(dy,1-dy,j==1)
       enddo
    enddo
  end subroutine
  subroutine diffusion
    integer x,y,u,v,c(3),peak,sat,m,rad,pass
    real cutoff,a,inv,total(3)
    cutoff=80.+15*k(8)
    do y=0,srch-1
       v=pad+y/4
       do x=0,srcw-1
          c=rgb(pic(x+x0,y+y0));peak=maxval(c)
          if(peak<=cutoff)cycle
          ! Paper and type are poor emitters. Hot, saturated leads are strong ones.
          sat=peak-minval(c)
          if(sat<65)cycle
          a=(peak-cutoff)/(255.-cutoff)*min(1.,(sat-65)*.012)
          u=pad+x/4
          light(:,u,v)=light(:,u,v)+a*c
       enddo
    enddo
    do pass=1,2
       rad=1+(k(9)+merge(1,-1,pass==1))/3
       inv=1./(rad+rad+1)
       do y=0,gh-1
          total=0
          do x=-rad,gw-1
             if(x+rad<gw)total=total+light(:,x+rad,y)
             m=x-rad-1
             if(m>=0)total=total-light(:,m,y)
             if(x>=0)scratch(:,x,y)=total*inv
          enddo
       enddo
       do x=0,gw-1
          total=0
          do y=-rad,gh-1
             if(y+rad<gh)total=total+scratch(:,x,y+rad)
             m=y-rad-1
             if(m>=0)total=total-scratch(:,x,m)
             if(y>=0)light(:,x,y)=max(0.,total*inv)
          enddo
       enddo
    enddo
  end subroutine
  recursive subroutine respond(band,bands)
    integer,intent(in)::band,bands
    real dt
    integer x,y,u,v,c(3),j,i,q,l,LHS(3),RHS(3),lap(3),edge(3),shift,bleed
    real dx,dy,h(3),out(3),up,down,decay,amp
    logical mono
    dt=frame_dt
    mono=any(k(1)==[3,4,5,7,8])
    up=0;down=0;decay=0
    if(k(19)>0)decay=exp(-dt/(.017*k(19)))
    if(k(20)>0)down=exp(-dt/(.016*k(20)))
    if(k(21)>0)up=exp(-dt/(.016*k(21)))
    amp=k(7)*.018
    i=(band*srch/bands)*srcw
    do y=band*srch/bands,(band+1)*srch/bands-1
       v=pad+(y+2)/4-1;dy=(mod(y+2,4)+.5)*.25
       do x=0,srcw-1
          q=pic(x+x0,y+y0);c=rgb(q)
          if(fx_lit)then
             u=pad+(x+2)/4-1;dx=(mod(x+2,4)+.5)*.25
             h=((1-dx)*light(:,u,v)+dx*light(:,u+1,v))*(1-dy)+&
               ((1-dx)*light(:,u,v+1)+dx*light(:,u+1,v+1))*dy
             c=min(255,c+nint(h*amp/(1.+maxval(h)*amp/70.)))
          endif
          if(mono)then
             l=(61*c(1)+160*c(2)+35*c(3))/256
             ! Keep alarm reds visible, separate the four cable inks.
             l=max(l,maxval(c)*46/100)
             select case(q)
             case(int(z'ff4351'));l=max(150,l)
             case(int(z'47e5b6'));l=211
             case(int(z'ff6939'));l=145
             case(int(z'59d3eb'));l=175
             case(int(z'dca2ff'));l=232
             end select
             c=colour(:,l)
          else if(k(1)==6)then
             l=sum(c)/3
             c=32+((7*c+l)/80)*8
          endif
          do j=1,3
             c(j)=gamma_lut(c(j),j)
          enddo
          if(allocated(store))then
             out=c
             if(.not.fx_reseed)then
                h=store(:,i)
                ! Passive matrices approach the target. Phosphors only
                ! contribute residual emission above the current drive.
                out=out+(h-out)*merge(down,up,h>out)
                if(decay>0)out=max(out,h*decay)
             endif
             ! A fast surface contribution keeps tiny moving glyphs readable.
             ! Never feed it back into the slow state (which would make the
             ! time constants dependent on presentation frequency).
             store(:,i)=out
             c=nint(.59*out+.41*c)
          endif
          lit(i)=pack3(c);i=i+1
       enddo
    enddo
    if(.not.allocated(softened))return
    ! A sliding three-tap beam kernel. RGB edge shift is antisymmetric.
    ! Chroma spread subtracts the common luminance of the Laplacian.
    q=5*(k(12)-2)+3*k(11)
    shift=11*k(11);bleed=6*k(10)
    do y=band*srch/bands,(band+1)*srch/bands-1
       i=y*srcw
       RHS=rgb(lit(i));c=RHS
       do x=0,srcw-1
          LHS=c;c=RHS
          if(x+1<srcw)RHS=rgb(lit(i+1))
          lap=LHS+RHS-c*2
          edge=lap*(q+bleed)-sum(lap)*(bleed/3)
          edge(1)=edge(1)+(LHS(1)-c(1))*shift
          edge(3)=edge(3)+(RHS(3)-c(3))*shift
          softened(i)=pack3(max(0,min(255,c+shifta(edge+128,8))))
          i=i+1
       enddo
    enddo
  end subroutine
  recursive subroutine glass_band(band,bands)
    integer,intent(in)::band,bands
    if(allocated(softened))then
       call expose(softened,frame_ns,band,bands)
    else
       call expose(lit,frame_ns,band,bands)
    endif
  end subroutine
  recursive subroutine expose(src,time,band,bands)
    integer,intent(in)::band,bands
    integer,intent(in)::src(0:)
    integer(8),intent(in)::time
    integer x,y,i,u,v,c(3),g(3),f,seed,row,divider
    seed=int(mod(time/20000000_8,65536_8))
    divider=-1
    if(patch)then
       if(lab_split>0)divider=(x0+srcw*lab_split/100)*ow/iw
       if(lab_compare)divider=ow
    endif
    ! Specialise the common path. A nine-bit gain times a colour byte fits easily
    ! in a default integer and the three gains share one cache word.
    if(.not.patch.and.k(6)==0)then
       do y=band*oh/bands,(band+1)*oh/bands-1
          do x=0,ow-1
             i=address(x,y)
             if(i<0)then
                fx_pixels(x,y)=int(z'04090D')
             else
                u=src(i);v=gain(x,y)
                c(1)=shiftr(shiftr(u,16)*shiftr(v,18)+128,8)
                c(2)=shiftr(ibits(u,8,8)*ibits(v,9,9)+128,8)
                c(3)=shiftr(iand(u,255)*iand(v,511)+128,8)
                fx_pixels(x,y)=shiftl(min(255,c(1)),16)+shiftl(min(255,c(2)),8)+min(255,c(3))
             endif
          enddo
       enddo
       return
    endif
    do y=band*oh/bands,(band+1)*oh/bands-1
       v=((2*y+1)*ih)/(2*oh)
       row=ieor(seed,y*7771)
       do x=0,ow-1
          i=address(x,y)
          if(i==-1.or.x<divider)then
             u=((2*x+1)*iw)/(2*ow)
             fx_pixels(x,y)=pic(u,v)
          else if(i<0)then
             fx_pixels(x,y)=int(z'04090D')
          else
             u=gain(x,y);g=[shiftr(u,18),ibits(u,9,9),iand(u,511)];c=rgb(src(i))
             f=0
             if(k(6)>0)then
                row=ieor(row,shiftl(row,13));row=ieor(row,shiftr(row,17));row=ieor(row,shiftl(row,5))
                f=(iand(row,31)-16)*k(6)/16
             endif
             c=min(255,max(0,(c*g+128)/256+f))
             fx_pixels(x,y)=pack3(c)
          endif
       enddo
    enddo
    if(patch.and.divider>=0.and.divider<ow)then
       fx_pixels(divider,max(lab_y*oh/ih,band*oh/bands):min((lab_y+lab_h)*oh/ih,(band+1)*oh/bands)-1)=int(z'FFEAA4')
    endif
  end subroutine
  subroutine fx_process(now)
    integer(8),intent(in)::now
    integer(8) mark(4)
    real dt
    if(.not.fx_active)return
    if(last_epoch/=visual_epoch.or.now<last_ns.or.now-last_ns>1000000000_8)fx_reseed=.true.
    dt=real(max(0_8,now-last_ns))*1.e-9
    if(fx_timing)call system_clock(mark(1))
    if(fx_lit)call diffusion
    if(fx_timing)call system_clock(mark(2))
    frame_dt=dt;frame_ns=now
    call scan_rows(respond)
    if(fx_lit)light=0
    if(fx_timing)call system_clock(mark(3))
    call scan_rows(glass_band)
    if(fx_timing)then
       call system_clock(mark(4))
       fx_cost(1:3)=mark(2:)-mark(:3);fx_cost(4)=mark(4)-mark(1)
    endif
    last_ns=now;last_epoch=visual_epoch;fx_reseed=.false.
  end subroutine
end module
