! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
  ! Dressing only. No power, addressing or media operation depends on this pass.
  subroutine paper_cabinets
    integer z,i,j,k,x,y,h,v,c,d,u,p,nearest,best,m,count_in
    character(2),parameter :: plaque(45:52)=[character(2)::'RD','PN','TR','TP','IN','KP','CS','TS']
    nearest=0;best=huge(1)
    do z=1,merge(nvisible,rack%n,viewport_valid)
       i=z
       if(viewport_valid)i=visible_parts(z)
       k=rack%c(i)%k
       if(.not.transport(k))cycle
       x=16*rack%c(i)%x+8-scrollx;y=16*rack%c(i)%y+8-scrolly
       if(x< -14.or.x>526.or.y<36.or.y>290)cycle
       if(within_reach(rack%c(i)))then
          d=abs(px-rack%c(i)%x*tile-128)+abs(py-(rack%c(i)%y+1)*tile)
          if(d<best)then
             best=d;nearest=i
          endif
       endif
       h=3*i-1;p=position_of(bits(i));count_in=freight%bin(h-1)%n
       v=holes(freight%bin(h),1,p)
       c=merge(orange,mint,k==g_punch.or.k==g_tpunch.or.k==g_press)
       if(btest(rack%c(i)%initial,0))c=steelc
       call soft(x-12,y-28,25,36,ink)
       call box(x-10,y-27,21,33,slate)
       call box(x-10,y-27,21,9,c)
       call center(x,y-26,plaque(k),1,ink)
       call box(x-8,y-16,17,12,deep)
       if(channels(k)==8)then
          do j=-1,1,2
             u=x+4*j
             call disk(u,y-10,4,ice);call disk(u,y-10,3,brown)
             call dot(u,y-10,peach)
             call dot(u+nint(2*cos(real(mod(p,10))*.628)),y-10+nint(2*sin(real(mod(p,10))*.628)),ink)
          enddo
       else
          do j=0,min(3,count_in-1)
             call box(x-6,y-7-j*2,13,1,paper)
          enddo
          if(freight%bin(h)%n>0.or.k==g_press)then
             call box(x-7,y-15,15,9,paper)
             call box(x-7,y-15,2,2,slate)
             do j=1,12
                if(btest(v,j-1))call dot(x-5+mod(j-1,6)*2,y-12+3*((j-1)/6),ink)
             enddo
          endif
       endif
       call box(x-9,y-3,19,2,ink)
       call box(x-8,y,17,2,steelc)
       if(freight%bin(h+1)%n>0)call box(x-7,y-2,15,5,paper)
       c=merge(orange,mint,btest(bits(i),29).or.btest(bits(i),30))
       do j=0,5
          call box(x-8+j*3,y+4,2,2,merge(c,ink,btest(v,j).or.btest(v,j+6)))
       enddo
       if(btest(bits(i),29))call stamp(x-2,y-10,'!',1,red)
    enddo
    if(nearest==0)return
    i=nearest;x=16*rack%c(i)%x+8-scrollx;y=16*rack%c(i)%y+8-scrolly
    k=rack%c(i)%k
    m=3*(len_trim(device(k))+3)+4
    x=max(m+2,min(510-m,x));y=max(39,y-43)
    call soft(x-m,y,2*m,12,ink)
    call center(x,y+2,'B  '//trim(device(k)),1,lemon)
  end subroutine
