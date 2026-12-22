! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
module schematic
  use cabinet
  implicit none
  integer,parameter :: lead_colour(5)=[mint,orange,sky,lilac,paper]
  character(2),parameter :: glyph(53)=[character(2)::'A','O','!','NA','NO','X','NX','>','T','SR','D','DL','C','TM','P',&
       '+','-','CT','1','0','S','B','P','U','C','SK','V','PC','IR','PR','DR','BR','PL','M','TP','LS','!!','L','CL',&
       '7','BI','HZ','EX','+','CR','CP','TR','TP','IN','KP','CS','TS','SY']
  character(11),parameter :: layers(0:2)=[character(11)::'HIDDEN','ACTIVE','ENGINEERING']
  ! Long shared trunks are rasterised once per visible scanline. Each
  ! entry stores the furthest endpoint and its paint code at that start.
  integer,allocatable,save :: spans(:,:,:)
  logical :: batched=.false.
  integer,allocatable :: visible_parts(:),visible_links(:)
  integer :: nvisible=0,nlinks=0,last_view(5)=0
contains
  subroutine merged_spans
    integer a,b,t,d,i,j,x,y,h,c,last,axis,stop_x,stop_y
    logical high
    do axis=1,2
       stop_x=merge((sw-1),(sh-1),axis==1); stop_y=merge((sh-1),(sw-1),axis==1)
       do j=0,stop_y
          last=-1; d=0
          do i=0,stop_x
             if(axis==1) then
                t=spans(i,j,1)
             else
                t=spans(j,i,2)
             endif
             if(t>0.and.ishft(t,-5)>=last) then
                last=ishft(t,-5); d=iand(t,31)
             endif
             if(i>last) cycle
             x=merge(i,j,axis==1); y=merge(j,i,axis==1)
             h=iand(d,3)+1
             high=btest(d,2)
             c=lead_colour(h)
             if(.not.high) c=mix(ink,c,145)
             if(btest(d,3)) c=merge(lemon,paper,high)
             if(h==1.or.mod(i,6+h)<6) pic(x,y)=c
             if(high.and.mod(i,7)==0) call dot(x,y-1,milk)
          enddo
       enddo
    enddo
  end subroutine
  subroutine terminal_xy(p,out,j,x,y,z,u,v)
    type(chip) p
    integer j,x,y,z,u,v,n,a,b
    logical out
    n=max(1,merge(outputs(p),inputs(p),out))
    b=((2*j-1)*z)/(2*n)-z/2; a=merge(1,-1,out)*(z/2-1)
    select case(p%rot)
    case(0)
       u=x+a; v=y+b
    case(1)
       u=x-b; v=y+a
    case(2)
       u=x-a; v=y-b
    case(3)
       u=x+b; v=y-a
    end select
  end subroutine
  subroutine draw_chip(p,x,y,z,value,faces)
    type(chip) p
    integer x,y,z,value,h,k,c,i,j,u,v,t,bg,r
    logical faces,on
    integer,parameter :: rgb(0:7)=[blue,red,mint,lemon,sky,lilac,ice,milk]
    integer,parameter :: horizontal(0:2)=[0,6,3]
    integer,parameter :: leds7(0:15)=[63,6,91,79,102,109,125,7,127,111,119,124,57,94,121,113]
    k=p%k; h=z/2-1; on=value>0
    c=merge(ice,frost,on); bg=merge(teal,slate,on)
    if(k>=g_high.and.k<=g_near) bg=merge(rust,brown,on)
    if(k>=g_door) bg=merge(teal,sea,on)
    call soft(x-h,y-h,z-1,z-1,ink)
    call box(x-h+1,y-h+1,z-3,z-3,bg)
    call box(x-h+2,y-h+1,z-5,1,merge(mint,steelc,on))
    r=max(2,h-3)
    select case(k)
    case(g_voice)
       call box(x-r,y-r,2*r+1,2*r+1,ink)
       do i=0,11
          u=x-r+i*(2*r+1)/12
          call box(u,y,max(1,(2*r+1)/12),r,merge(gold,milk,btest(value,i)))
          if(btest(value,i))call line(u,y-1,u,y-r,mint)
       enddo
    case(g_reader:g_coil)
       call box(x-r-1,y-r,2*r+3,r*2+1,deep)
       if(channels(k)==8)then
          do i=-1,1,2
             call disk(x+i*r/2,y-1,max(2,r/2),milk)
             call dot(x+i*r/2,y-1,ink)
          enddo
       else
          call box(x-r,y-r+1,2*r+1,r+2,paper)
          call dot(x-r,y-r+1,ink)
          if(k==g_bin.or.k==g_stock)call box(x-r,y,2*r+1,1,brown)
       endif
       if(k==g_press.or.k==g_punch.or.k==g_tpunch)call box(x-1,y-r-1,3,r+1,orange)
       call box(x-r,y+r-1,2*r+1,2,merge(mint,steelc,on))
       if(k>=g_bin)call box(x-1,y+r-1,3,2,orange)
    case(g_key,g_button)
       call box(x-2,y-r,5,r*2+1,ink)
       call box(x-2,y+merge(-r,r-2,on),5,3,merge(mint,orange,on))
       if(h>=7) call stamp(x-6,y-3,'E',1,milk)
    case(g_plate)
       call box(x-r,y+2,2*r,2,ink)
       call box(x-r,y+merge(1,-1,on),2*r,2,merge(mint,gold,on))
    case(g_lamp,g_rgb)
       call disk(x,y,r+1,ink)
       t=merge(lemon,steelc,on)
       if(k==g_rgb) t=rgb(iand(value,7))
       call disk(x,y,r,t)
       if(on) then
          call box(x-1,y-r+1,2,max(1,r-1),milk)
       else
          call disk(x,y,r-1,deep)
       endif
    case(g_panel)
       do j=0,3
          call box(x-3+4*mod(j,2),y-3+4*(j/2),3,3,merge(lemon,ink,btest(value,j)))
       enddo
    case(g_digit)
       call box(x-3,y-4,7,9,ink)
       t=leds7(iand(value,15))
       do j=0,2
          if(btest(t,horizontal(j))) call box(x-1,y-4+4*j,3,1,lemon)
       enddo
       do j=0,1
          if(btest(t,j+1)) call box(x+2,y-3+4*j,1,3,lemon)
          if(btest(t,5-j)) call box(x-2,y-3+4*j,1,3,lemon)
       enddo
    case(g_door,g_floor,g_bridge)
       if(on) then
          call box(x-h,y-h,z-1,z-1,merge(rust,teal,k==g_door))
          do i=1,2*h-2,4
             call line(x-h+i,y+h-2,x-h+i+2,y-h+2,merge(peach,mint,k==g_door))
          enddo
          call frame(x-h,y-h,z-1,z-1,merge(gold,milk,k==g_door))
       else
          call box(x-h,y-h,z-1,z-1,ink)
          call frame(x-h,y-h,z-1,z-1,teal)
          call box(x-2,y-1,5,2,mint)
       endif
    case(g_clock)
       call line(x-r,y+2,x-1,y+2,c); call line(x-1,y+2,x-1,y-2,c)
       call line(x-1,y-2,x+r,y-2,c)
    case(g_spike,g_beam)
       call box(x-h+1,y-h+1,z-3,z-3,merge(red,deep,on)); call stamp(x-2,y-3,'!',1,milk)
    case default
       if(h>=7.or.len_trim(glyph(k))==1) then
          call center(x,y-3,glyph(k),1,milk)
       else
          call center(x,y-3,glyph(k)(2:2),1,milk)
          call dot(x-3,y-3,orange)
       endif
    end select
    if(.not.faces) return
    do i=0,1
       do j=1,merge(outputs(p),inputs(p),i==1)
          call terminal_xy(p,i==1,j,x,y,z,u,v)
          if(fx_mono)then
             call box(u-1,v-1,3,3,milk)
             if(i==0)call dot(u,v,ink)
          else
             call box(u-1,v-1,3,3,ink)
             call box(u-1,v-1,2,2,merge(gold,sky,i==1))
          endif
       enddo
    enddo
  end subroutine
  subroutine strand(x,y,u,v,ch,high,focus_net)
    integer x,y,u,v,ch,i,n,c,a,b,first,last
    logical high,focus_net
    if(max(x,u)<0.or.min(x,u)>=sw.or.max(y,v)<0.or.min(y,v)>=sh) return
    if(batched.and.ch<=4) then
       c=ch-1+merge(4,0,high)+merge(8,0,focus_net)
       if(y==v) then
          a=max(0,min(x,u)); b=min((sw-1),max(x,u))
          spans(a,y,1)=max(spans(a,y,1),32*b+c)
       else
          a=max(0,min(y,v)); b=min((sh-1),max(y,v))
          spans(x,a,2)=max(spans(x,a,2),32*b+c)
       endif
       return
    endif
    n=max(1,abs(x-u)+abs(y-v))
    first=max(0,-x,x-(sw-1),-y,y-(sh-1))
    last=n-max(0,-u,u-(sw-1),-v,v-(sh-1))
    c=lead_colour(ch)
    if(.not.high) c=mix(ink,c,145)
    if(focus_net) c=merge(lemon,paper,high)
    if(y==v) then
       call box(min(x,u),y-1,abs(x-u)+1,3,ink)
    else
       call box(x-1,min(y,v),3,abs(y-v)+1,ink)
    endif
    do i=first,last
       a=x+((u-x)/n)*i; b=y+((v-y)/n)*i
       if(mod(i,6+ch)>=6.and.ch>1) cycle
       call dot(a,b,c)
       if(high.and.mod(i,7)==0) call dot(a,b-1,milk)
    enddo
  end subroutine
  subroutine trace_wire(x,y,u,v,ch,bend,loopback,high,focus_net,z)
    integer x,y,u,v,ch,bend,z,t,k
    logical loopback,high,focus_net
    t=ch-2
    if(loopback) then
       if(y==v) then
          k=y-z+t
          call strand(x,y,x,k,ch,high,focus_net)
          call strand(x,k,u,k,ch,high,focus_net)
          call strand(u,k,u,v,ch,high,focus_net)
       else
          k=x+z+t
          call strand(x,y,k,y,ch,high,focus_net)
          call strand(k,y,k,v,ch,high,focus_net)
          call strand(k,v,u,v,ch,high,focus_net)
       endif
    else if(y==v.or.x==u) then
       call strand(x,y,u,v,ch,high,focus_net)
    else if(bend==0) then
       k=(x+u)/2+t
       call strand(x,y,k,y,ch,high,focus_net); call strand(k,y,k,v,ch,high,focus_net)
       call strand(k,v,u,v,ch,high,focus_net)
    else
       k=(y+v)/2+t
       call strand(x,y,x,k,ch,high,focus_net); call strand(x,k,u,k,ch,high,focus_net)
       call strand(u,k,u,v,ch,high,focus_net)
    endif
  end subroutine
  ! Cache candidate indices, never signals. A ray can enter the view even
  ! with its emitter off screen. Wires use both endpoints plus bend margin.
  subroutine refresh_view(dx,dy,z)
    integer dx,dy,z,i,a,b,x,y,stat
    if(viewport_valid.and.all(last_view==[dx,dy,z,sw,sh]))return
    viewport_valid=.false.
    if(allocated(visible_parts))then
       if(size(visible_parts)/=rack%n)deallocate(visible_parts)
    endif
    if(allocated(visible_links))then
       if(size(visible_links)/=rack%m)deallocate(visible_links)
    endif
    if(.not.allocated(visible_parts))then
       allocate(visible_parts(rack%n),stat=stat)
       if(stat/=0)return
    endif
    if(.not.allocated(visible_links))then
       allocate(visible_links(rack%m),stat=stat)
       if(stat/=0)return
    endif
    nvisible=0;nlinks=0
    do i=1,rack%n
       associate(p=>rack%c(i))
         x=dx+p%x*z;y=dy+p%y*z
         if(p%k/=g_beam.and.p%k/=g_ray)then
            if(x< -z.or.x>sw+z.or.y< -z.or.y>sh+z)cycle
         endif
         nvisible=nvisible+1;visible_parts(nvisible)=i
       end associate
    enddo
    do i=1,rack%m
       a=wiring_map%a(i);b=wiring_map%b(i)
       associate(s=>rack%c(a),d=>rack%c(b))
         if(dx+min(s%x,d%x)*z>sw+2*z.or.dx+max(s%x,d%x)*z< -2*z)cycle
         if(dy+min(s%y,d%y)*z>sh+2*z.or.dy+max(s%y,d%y)*z< -2*z)cycle
       end associate
       nlinks=nlinks+1;visible_links(nlinks)=i
    enddo
    last_view=[dx,dy,z,sw,sh];viewport_valid=.true.
  end subroutine
  subroutine loom(dx,dy,z,mode,selected_net)
    integer dx,dy,z,mode,selected_net,i,x,y,u,v,a,b,n,j,k,t
    integer cursor
    logical high,highlight
    call refresh_view(dx,dy,z)
    if(mode>0) then
       if(allocated(spans)) then
          if(size(spans,1)/=sw.or.size(spans,2)/=sh) deallocate(spans)
       endif
       if(rack%m>4096.and..not.allocated(spans)) allocate(spans(0:sw-1,0:sh-1,2),stat=t)
       batched=rack%m>4096.and.allocated(spans)
       do j=0,merge(1,0,selected_net>0)
          if(batched) spans=0
          do cursor=1,merge(nlinks,rack%m,viewport_valid)
             i=cursor
             if(viewport_valid)i=visible_links(cursor)
             associate(w=>rack%l(i))
               a=wiring_map%a(i); b=wiring_map%b(i)
               n=wiring_map%net((2*a-1)*wiring_map%bank+w%op); high=volts(n)==1
               if(w%ch==5)high=freight%bin(3*a-1)%n>0.or.freight%bin(3*a-2)%n>0
               highlight=selected_net==n.and.w%ch/=5
               if(highlight.neqv.(j==1)) cycle
               if(mode==1.and..not.high) cycle
               associate(s=>rack%c(a),d=>rack%c(b))
                 if(dx+min(s%x,d%x)*z>sw+2*z.or.dx+max(s%x,d%x)*z< -2*z) cycle
                 if(dy+min(s%y,d%y)*z>sh+2*z.or.dy+max(s%y,d%y)*z< -2*z) cycle
                 call terminal_xy(s,.true.,w%op,dx+s%x*z,dy+s%y*z,z,x,y)
                 call terminal_xy(d,.false.,w%ip,dx+d%x*z,dy+d%y*z,z,u,v)
               end associate
               call trace_wire(x,y,u,v,w%ch,w%bend,a==b,high,highlight,z)
             end associate
          enddo
          if(batched) call merged_spans
       enddo
       batched=.false.
    endif
    do cursor=1,merge(nvisible,rack%n,viewport_valid)
       i=cursor
       if(viewport_valid)i=visible_parts(cursor)
       associate(p=>rack%c(i))
         k=p%k
         if(k==g_beam.or.k==g_ray) then
            if(bits(i)/=0.or.(mode==2.and.k==g_ray)) then
               call bounds_of(p,x,y,u,v)
               if(dx+z*(x/tile)-z/2>(sw-1).or.dx+z*(u/tile)<0.or.dy+z*(y/tile)-z/2>(sh-1).or.dy+z*(v/tile)<0) cycle
               t=merge(red,sky,k==g_beam)
               call box(dx+z*(x/tile)-z/2,dy+z*(y/tile)-z/2,z*((u-x)/tile),z*((v-y)/tile),mix(ink,t,76))
               call line(dx+z*(x/tile),dy+z*(y/tile),dx+z*(u/tile-1),dy+z*(v/tile-1),t)
            endif
         endif
         if(mode==0.and.(k<=g_low.or.k==g_joint)) cycle
         if(mode==1.and.k<=g_low.and..not.btest(bits(i),0)) cycle
         x=dx+p%x*z; y=dy+p%y*z
         if(x< -z.or.x>sw+z.or.y< -z.or.y>sh+z) cycle
         t=int(iand(bits(i),15_8))
         if(k<g_count.or.k==g_lift) t=iand(t,1)
         if(k==g_voice)t=int(bits(i))
         if(transport(k))t=merge(1,0,freight%bin(3*i-1)%n>0.or.freight%bin(3*i-2)%n>0)
         call draw_chip(p,x,y,z,t,mode==2)
         if(transport(k).and.z>=12)then
            if(btest(bits(i),29).or.btest(bits(i),30))call stamp(x-2,y-4,'!',1,red)
            if(freight%bin(3*i-1)%n>0)then
               u=position_of(bits(i))
               v=columns_of(freight%bin(3*i-1))
               call box(x-z/4+(u-1)*(z/2)/v,y+z/2-4,2,3,lemon)
            endif
            if(freight%bin(3*i)%n>0)call box(x+2,y+2,4,2,paper)
         endif
       end associate
    enddo
  end subroutine
end module
