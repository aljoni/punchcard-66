! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! The equipment behind the live circuit. Use subdued values to
! separate the back wall from the collision surfaces.
module cabinet
  use panel
  implicit none
contains
  subroutine stud(x,y,c)
    integer x,y,c
    call soft(x-2,y-2,5,5,ink)
    call box(x-1,y-1,3,3,c)
    call box(x-1,y,2,1,ink)
  end subroutine
  subroutine panel_box(x,y,w,h,hi,c,lo)
    integer x,y,w,h,hi,c,lo
    call soft(x-2,y-2,w+4,h+5,ink)
    call soft(x,y,w,h,lo)
    call soft(x,y,w,h-2,c)
    call box(x+2,y,w-4,1,hi)
    call box(x,y+2,1,h-5,hi)
  end subroutine
  subroutine leds(x,y,n,t,c)
    integer x,y,n,t,c,i,k
    do i=0,n-1
       k=slate
       if(mod(i*i*31+i*(t/22)+t/37,19)<6) k=c
       call box(x+i*5,y,3,3,ink)
       call box(x+i*5,y,3,2,k)
    enddo
  end subroutine
  subroutine scope(x,y,w,h,t,fg,bg)
    integer x,y,w,h,t,fg,bg,i,v,u
    call soft(x-2,y-2,w+4,h+4,ink)
    call soft(x,y,w,h,bg)
    do i=4,w-2,8
       call box(x+i,y,1,h,mix(bg,fg,26))
    enddo
    do i=h/2-8,h-1,8
       call box(x,y+i,w,1,mix(bg,fg,26))
    enddo
    u=y+h/2
    do i=0,w-1
       v=y+h/2+nint(h*(.19*sin(.18*i+t*.034)+.13*cos(.38*i-t*.056)))
       call box(x+i,min(u,v),1,abs(v-u)+1,fg)
       u=v
    enddo
  end subroutine
  subroutine cable(x,y,w,h,c)
    integer x,y,w,h,c,i,j,k
    do k=3,0,-1
       do i=0,w
          j=y+4*h*i*(w-i)/(w*w)
          call disk(x+i,j,k,merge(ink,c,k>=2))
       enddo
    enddo
    call box(x-4,y-3,9,7,ink)
    call box(x+w-4,y-3,9,7,ink)
  end subroutine
! Wide central equipment bay.
  subroutine instrument(x,y,t,style,hi,mid,lo,accent)
    integer x,y,t,style,hi,mid,lo,accent,i,j,u,v,c,k,p
    call panel_box(x,y,161,149,hi,mid,ink)
    call soft(x+6,y+7,149,111,lo)
    select case(style)
    case(1)
       ! High-capacity tape transport.
       do i=0,1
          u=x+45+i*71
          call reel(u,y+49,33,t/2,1-2*i,hi,mix(hi,mid,80),lo)
          call line(u-31,y+60,u-14,y+97,hi)
          call disk(u-8,y+94,6,ink)
          call disk(u-8,y+94,4,hi)
          call disk(u+13,y+91,5,mid)
       enddo
       call box(x+37,y+100,72,1,hi)
       call box(x+71,y+92,19,7,ink)
    case(2)
       ! Ferrite cores threaded on a backplane.
       do j=0,6
          call box(x+11,y+20+j*14,138,1,hi)
       enddo
       do i=0,8
          u=x+24+i*14
          call box(u,y+10,1,103,hi)
          do j=0,6
             v=y+20+j*14
             c=mid
             if(mod(i*33+j*13+t/80,17)<2) c=accent
             call disk(u,v,6,ink)
             call disk(u,v,5,c)
             call disk(u,v,2,lo)
             k=merge(4,-4,mod(i+j,2)==1)
             call line(u-4,v+k,u+4,v-k,hi)
          enddo
       enddo
    case(3)
       call scope(x+14,y+15,133,74,t,accent,lo)
       do i=0,7
          u=x+23+i*16
          call disk(u,y+103,6,hi)
          call disk(u,y+103,5,mid)
          call line(u,y+103,u+mod(i*5,7)-2,y+99,lo)
       enddo
    case(4)
       ! Power triodes with a warm filament.
       do i=0,3
          u=x+24+i*37
          call disk(u,y+32,14,hi)
          call box(u-14,y+32,29,65,hi)
          call disk(u,y+32,12,mid)
          call box(u-12,y+32,25,64,mid)
          call box(u-10,y+27,2,54,hi)
          call box(u-7,y+39,15,36,lo)
          do j=-4,4,4
             call box(u+j,y+32,1,58,accent)
          enddo
          do j=1,9
             call box(u-8,y+36+j*4,17,2,hi)
          enddo
          p=nint(10*sin(t*.04+i))
          call glow(u,y+58,25,accent,65+p)
          call box(u-14,y+88,29,16,ink)
          call box(u-12,y+91,25,3,hi)
          call box(u-12,y+96,25,3,mid)
       enddo
    end select
    call box(x+6,y+122,149,18,lo)
    call leds(x+12,y+128,13,t,accent)
    call leds(x+12,y+133,13,t+260,hi)
    call stamp(x+92,y+128,'PC-66 / '//two(room),1,hi)
  end subroutine
  subroutine racks(t,style)
    integer t,style,x,y,i,j,k,p,q,col,lo,mid,hi,accent,hue,z
    integer,parameter :: bases(4)=[int(z'183442'),int(z'2b2e42'),int(z'163637'),int(z'352c39')]
    integer,parameter :: shades(4)=[sky,lilac,mint,orange]
    hue=mod(style-1,4)+1
    mid=bases(hue); lo=mix(mid,ink,110); hi=mix(mid,frost,42)
    accent=mix(shades(hue),mid,151)
    call box(0,0,512,288,ink)
    do i=0,6
       x=i*88-9-mod(style*29,60)
       call box(x,0,85,274,lo)
       call box(x+2,0,2,270,hi)
       call box(x+80,0,2,270,mid)
       do j=0,2
          k=mod(i*11+j*7+style*5,5)
          y=26+j*85
          call panel_box(x+7,y,70,79,hi,mid,ink)
          select case(k)
          case(0)
             call soft(x+11,y+6,62,42,lo)
             do p=0,1
                call reel(x+26+31*p,y+23,13,t+i*80,1-2*p,hi,mid,ink)
                call disk(x+31+20*p,y+42,3,hi)
             enddo
             call box(x+13,y+55,58,13,lo)
             call leds(x+16,y+59,10,t+i,accent)
          case(1)
             call scope(x+16,y+10,52,30,t+i*61,accent,lo)
             do p=0,2
                call leds(x+15,y+49+p*7,11,t+p*30,hi)
             enddo
          case(2,3)
             do p=0,4
                call box(x+12,y+5+14*p,60,12,lo)
                do q=0,6
                   z=x+15+q*5
                   col=mid
                   if(mod(i*3+q+p+t/72,5)==0) col=hi
                   call box(z,y+7+p*14,3,8,col)
                enddo
                call leds(x+54,y+8+14*p,3,t+i*30+p*8,accent)
             enddo
          case default
             do p=0,7
                call box(x+15,y+7+p*3,54,1,lo)
             enddo
             do p=0,5
                call disk(x+19+p*9,y+46,3,ink)
                call disk(x+19+p*9,y+64,3,ink)
             enddo
             call cable(x+19,y+45,36,24,hi)
             call cable(x+28,y+45,36,12,lo)
          end select
       enddo
    enddo
    x=174-mod(style*29,60)+88*(mod(style+1,3)-1)
    call instrument(x,46+mod(style+1,2)*38,t,hue,hi,mid,lo,accent)
    do i=1,3
       x=mod(157*i+style*61,430)
       call cable(x,24,50+i*13,12+i*6,hi)
    enddo
    do j=192,269
       do i=0,511
          pic(i,j)=mix(pic(i,j),ink,(j-192)*2)
       enddo
    enddo
    do i=1,36
       x=mod(i*i*53+t/7,512)
       y=244-mod(i*47+t/(3+mod(i,5)),212)
       call dot(x,y,accent)
    enddo
  end subroutine

  subroutine console(t)
    integer t,i,j,x,y
    call panel_box(319,21,176,220,milk,paper,brown)
    call box(322,35,170,100,brown)
    call panel_box(326,38,162,93,steelc,slate,deep)
    call stamp(333,25,'SERIES 66',1,brown)
    call box(395,25,72,6,sand)
    do i=0,3
       call box(443+i*6,25,4,6,rust)
    enddo
    call stud(325,28,sand)
    call stud(488,28,sand)
    do i=0,1
       x=368+i*78
       call reel(x,77,33,t,1-2*i,milk,sand,brown)
       call disk(x,77,6,ink)
       call disk(x,77,3,orange)
       call line(x-30,91,x-14,119,peach)
       call disk(x-11,117,5,ink)
       call disk(x-11,117,3,paper)
       call box(x-10,121,27,1,peach)
    enddo
    call box(359,121,82,1,peach)
    call box(324,138,166,96,sand)
    call panel_box(328,143,158,85,blue,slate,deep)
    do i=0,1
       x=336+108*i
       do j=0,6
          call leds(x,153+6*j,7,t+i*18+j*67,merge(gold,mint,mod(j,3)==1))
       enddo
       do y=201,219,6
          call box(x,y,35,3,ink)
          call box(x,y+3,35,1,steelc)
       enddo
    enddo
    call cable(339,192,43,31,orange)
    call cable(432,194,40,24,sky)
    call panel_box(299,237,218,24,milk,sand,brown)
    do i=0,10
       x=308+i*19
       call soft(x,243,15,10,brown)
       call box(x+1,243,13,7,merge(orange,paper,mod(i,3)==0))
       call box(x+2,243,11,2,milk)
    enddo
    call box(300,262,212,26,deep)
    call box(302,264,210,2,steelc)
    call leds(311,274,12,t,mint)
    call stamp(433,272,'UNIT  06',1,paper)
    call glow(407,171,64,ink,115)
    call bot(406,236,4,-1,0,t,mint)
    call glow(394,129,14,orange,45)
    call glint(462,129,2+mod(t/20,3),lemon)
    call glint(346,176,1+mod(t/17,3),milk)
  end subroutine
end module
