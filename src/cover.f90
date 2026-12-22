! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! The print room uses the usual title plate, maintenance sprite, equipment
! and glyphs on a 640 x 320 aperture. All dimensions here are art pixels.
module cover
  use display, only: logo
  use projects, only: print_sample,layout,holes
  use cabinet, only: mix,room,panel_box,leds,scope,stud,cable,instrument
  use glass, only: pic,sw,sh
  implicit none
  private
  public :: compose,scenes
  character(16),parameter :: scenes(3)=[character(16)::'machine-room','programmer','living-computer']
  include 'paint.inc'
  integer,parameter :: night=int(z'040c19'),carbon=int(z'081929'), &
       marine=int(z'107887'),aqua=int(z'42ffe0'),ember=int(z'fc4d21'),cream=int(z'ffefc5')
contains
  subroutine compose(scene,t)
    integer scene,t
    room=6
    pic=night
    select case(scene)
    case(1)
       call machine_room(t)
    case(2)
       call programmer(t)
    case(3)
       call living_computer(t)
    end select
  end subroutine

  ! Quantised illumination keeps the pixel steps even on large surfaces.
  subroutine pool(x,y,rx,ry,c,energy)
    integer x,y,rx,ry,c,energy,u,v,d,k
    do v=max(0,y-ry),min(sh-1,y+ry)
       k=256-((v-y)*16)**2/ry**2
       do u=max(0,x-rx),min(sw-1,x+rx)
          d=k-((u-x)*16)**2/rx**2
          if(d>0)pic(u,v)=mix(pic(u,v),c,4*((d*d*energy)/262144))
       enddo
    enddo
  end subroutine

  subroutine lamp(x,y,c)
    integer x,y,c
    call soft(x-4,y-4,9,9,steelc)
    call soft(x-4,y-5,9,9,night)
    call soft(x-2,y-3,5,5,c)
    call box(x-1,y-3,3,2,milk)
    call glow(x,y,14,c,62)
  end subroutine

  subroutine flash(x,y,r,c)
    integer x,y,r,c
    call glow(x,y,r*3,c,80)
    call glint(x,y,r,c)
    call glint(x,y,r/2,milk)
  end subroutine

  subroutine plate(x,y)
    integer x,y,i,edge(17)
    call box(x-3,y-3,284,151,night)
    call box(x+3,y+5,283,151,night)
    ! The original title's top edge overprints by 16 dots. Retain the
    ! surrounding artwork when placing it against a bright background.
    edge=pic(x+278:x+294,y)
    call logo(x,y)
    pic(x+278:x+294,y)=edge
    do i=0,16
       call box(x+261+i,y+i,17-i,1,night)
       call dot(x+260+i,y+i,milk)
    enddo
    call box(x,y,1,141,milk)
    call box(x+277,y+18,1,123,sand)
    call box(x,y+142,278,1,sand)
    call box(x,y+144,278,2,brown)
    call box(x+1,y+143,276,1,peach)
  end subroutine

  subroutine caption(x,y)
    integer x,y,i
    call box(x-133,y-6,266,27,night)
    call center(x,y,'POWERED BY FORTRAN',2,ice)
    do i=0,3
       call box(x-130+i*5,y+2,3,10,orange)
       call box(x+112+i*5,y+2,3,10,orange)
    enddo
  end subroutine

  subroutine unit(x,y,s,t,pose,face)
    integer x,y,s,t,pose,u,v,k,face
    call pool(x,y-12*s,13*s,16*s,night,160)
    call bot(x,y,s,face,pose,t-40,aqua)
    u=x-3*face*s;v=y-27*s
    v=v+s/2
    call pool(u,v,6*s,4*s,orange,50)
    call glow(u,v,2*s,orange,92)
    call glow(u,v,s,lemon,128)
    do k=-2,3,5
       call glow(x+face*s*k,y-16*s+s/2,3*s,aqua,53)
    enddo
  end subroutine

  ! A flexible punched strip. Columns retain their holes as the paper curls.
  subroutine ribbon(x,endx,y,rise,amp,phase,base)
    integer x,endx,y,rise,amp,phase,base,i,j,u,v,c,p,shade
    real a
    do u=x,endx
       i=u-x
       a=(i+phase)*.022
       v=y+rise*i/(endx-x)+nint(amp*sin(a))
       shade=80+nint(68*sin(a+.65))
       c=mix(base,brown,shade)
       call box(u,v-1,1,33,night)
       call box(u,v,1,28,c)
       call dot(u,v,mix(c,milk,156))
       call dot(u,v+27,brown)
       p=i/5
       if(mod(i,5)==0)call box(u,v+10,1,1,ink)
       if(mod(i,5)>1)cycle
       do j=0,7
          if(btest(mod(p*p*13+p*97+38,251),j))call box(u,v+2+j*3+merge(2,0,j>=3),1,2,night)
       enddo
    enddo
  end subroutine

  subroutine spindle(x,y,r,t,d)
    integer x,y,r,t,d,i
    call disk(x,y+3,r+7,night)
    call disk(x,y,r+4,marine)
    call disk(x,y,r+3,night)
    call reel(x,y,r,t,d,ice,int(z'518c90'),carbon)
    call disk(x,y,r/4,ink)
    call disk(x,y,r/7,ember)
    call disk(x,y,r/9,peach)
    call disk(x,y,r/18,night)
    do i=-1,1,2
       call box(x+i*r/5-1,y-1,3,3,sand)
    enddo
    call pool(x,y-r/2,r,r*2,sky,42)
    call glow(x,y,r/3,orange,56)
  end subroutine

  subroutine rack(x,y,t)
    integer x,y,t,i,j
    call panel_box(x,y,76,282,blue,deep,night)
    call box(x+4,y+3,68,272,carbon)
    do i=0,6
       call panel_box(x+7,y+6+38*i,62,34,slate,deep,night)
       do j=0,3
          call leds(x+11,y+11+38*i+6*j,11,t+i*97+j*83,merge(teal,steelc,j==1))
       enddo
    enddo
  end subroutine

  ! Tip the same gold Key Card towards the outstretched hand. Integer
  ! column offsets keep both the perforations and the outline sharp.
  subroutine rising_card
    integer prior(54,36),tile(54,36),i,y
    prior=pic(341:394,188:223)
    call card(368,206,3)
    tile=pic(341:394,188:223)
    pic(341:394,188:223)=prior
    do i=1,54
       y=188+(27-i)/5
       where(tile(i,:)/=prior(i,:))pic(i+340,y:y+35)=tile(i,:)
    enddo
  end subroutine

  subroutine machine_room(t)
    integer t,i,x,k
    do i=0,7
       call rack(85*i-14,-8,t+19*i)
    enddo
    call instrument(103,-78,t,3,blue,slate,carbon,teal)
    call box(182,47,74,13,carbon)
    call leds(190,51,12,t,mint)
    do i=0,3
       x=50+14*i
       k=25+5*i
       call line(-1,k,228-i*6,k,teal)
       call line(228-i*6,k,266-i*6,k-38,teal)
       call disk(x,k,3,night)
       call disk(x,k,1,merge(mint,teal,i==2))
    enddo
    call pool(58,0,147,112,marine,90)
    call cable(-31,-9,145,61,blue)
    call cable(74,-22,235,60,marine)
    call cable(82,-22,240,70,blue)
    call pool(122,145,310,225,night,175)
    call pool(34,141,51,149,teal,100)
    ! The reader stands in front of a wide, double-spool transport.
    call panel_box(302,-14,329,300,steelc,slate,night)
    call panel_box(312,-5,309,199,marine,deep,night)
    call pool(474,142,252,178,marine,190)
    do i=0,1
       k=2*i-1;x=467+k*77
       call spindle(x,79,69,t,k)
       call line(x+k*63,106,x+k*39,169,sky)
       call disk(x+k*34,166,8,night)
       call disk(x+k*34,166,5,steelc)
       call line(x+k*34,171,465,171,sky)
       call dot(x+k*34-1,164,ice)
       call box(x+k*34-3,181,7,1,teal)
    enddo
    call panel_box(317,195,302,80,steelc,slate,night)
    do i=0,5
       call leds(543,203+7*i,14,t+79*i,merge(mint,orange,mod(i,3)/=0))
    enddo
    call cable(582,242,44,19,sky)
    call pool(422,147,182,139,night,115)
    call pool(460,126,88,76,mint,115)
    call pool(380,196,116,107,teal,108)
    call pool(230,135,188,178,night,152)
    call pool(154,143,200,114,marine,76)
    call plate(36,65)
    call caption(170,232)
    call box(49,221,243,1,blue)
    call box(49,256,243,1,blue)
    call unit(469,270,8,t,3,-1)
    call pool(407,192,58,68,ember,32)
    call panel_box(300,269,356,54,milk,sand,brown)
    call box(300,270,350,4,paper)
    call panel_box(310,279,342,40,steelc,deep,night)
    call stamp(429,288,'UNIT 06',2,paper)
    call stud(419,295,steelc)
    call stud(527,295,steelc)
    call scope(544,284,76,22,t,mint,ink)
    do i=0,2
       call lamp(541+14*i,258,merge(orange,teal,i==0))
    enddo
    call panel_box(310,230,98,85,milk,paper,sand)
    call panel_box(316,236,86,17,brown,ink,steelc)
    call leds(322,262,10,t,mint)
    call lamp(392,262,orange)
    call pool(363,220,75,60,ember,72)
    call rising_card
    do i=0,2
       call box(349+8*i,226-i,1,7+i,orange)
       call box(349+8*i,225-i,1,4,lemon)
    enddo
    call glow(369,211,32,gold,34)
    call box(333,241,50,2,orange)
    call box(338,241,40,1,lemon)
    call glow(359,241,21,orange,81)
    call panel_box(302,275,112,45,milk,sand,brown)
    call soft(310,278,54,39,ink)
    call box(354,282,6,31,steelc)
    call ribbon(-10,352,282,-3,14,55,cream)
    call box(350,280,5,35,brown)
    call box(350,281,3,32,peach)
    do i=0,4
       call box(375,282+6*i,27,3,brown)
       call box(375,285+6*i,27,1,paper)
    enddo
    call flash(339,194,6,lemon)
    call flash(398,178,3,milk)
    call flash(379,168,2,peach)
    call flash(552,30,3,ice)
    call flash(55,45,2,aqua)
    call flash(566,151,4,ice)
  end subroutine

  ! Use the actual twelve rows of the sample machine's Night Traffic card.
  subroutine proof_card(x,y)
    integer x,y,i,j,k,u,v,c,m
    type(layout) sample
    call print_sample(sample,1)
    do i=-3,181
       u=x+i
       v=y-i/7
       call box(u,v-3,1,70,night)
       if(i<0.or.i>178)cycle
       k=max(0,10-i)
       call box(u,v+k,1,63-k,brown)
       call box(u,v+k,1,61-k,cream)
       call box(u,v+k,1,2,milk)
       call box(u,v+56,1,5,sand)
       call dot(u,v+13,sand)
       if(i>=14.and.i<68)call box(u,v+5,1,5,ember)
       if(i>=141.and.i<169.and.mod(i,4)<2)call box(u,v+5,1,5,brown)
       if(i<10.or.i>=170.or.mod(i,2)/=0)cycle
       m=holes(sample%wiring%stock(1)%parcel,1,1+(i-10)/2)
       do j=0,11
          c=merge(ink,sand,btest(m,j))
          call box(u,v+16+3*j,1,merge(3,1,c==ink),c)
       enddo
    enddo
    call flash(x+161,y-22,6,lemon)
  end subroutine

  subroutine keyboard(x,y,n)
    integer x,y,n,i,j,c,u,v
    call panel_box(x,y,n*19+16,90,milk,paper,sand)
    call panel_box(x+5,y+5,n*19+6,80,brown,deep,ink)
    do j=0,3
       do i=0,n-1
          u=x+9+19*i;v=y+10+j*16
          c=cream
          if(i<2.or.i==n-1)c=orange
          if(j==0.and.i>n-6)c=mint
          call soft(u-1,v+1,18,15,ink)
          call soft(u,v,16,13,mix(c,ink,127))
          call soft(u+1,v,14,9,c)
          call box(u+2,v,12,1,milk)
          call box(u+5,v+3,6,1,mix(c,ink,92))
       enddo
    enddo
  end subroutine

  subroutine programmer(t)
    integer t,i,x
    do i=0,7
       call rack(i*83-6,-7,t+i*33)
    enddo
    call panel_box(-18,-29,263,305,sand,brown,ink)
    call panel_box(-6,-25,241,290,peach,int(z'422333'),ink)
    call reel(80,105,119,t,1,peach,rust,int(z'301e2e'))
    call instrument(246,-36,t,4,rust,int(z'5d3030'),ink,peach)
    call cable(198,-24,193,64,orange)
    call cable(197,-18,234,69,blue)
    call pool(142,132,310,239,ember,136)
    call pool(472,115,245,173,night,237)
    call pool(612,127,148,241,marine,108)
    call plate(318,43)
    call panel_box(290,204,370,139,steelc,slate,night)
    do i=0,2
       call leds(308,212+i*6,59,t+91*i,merge(mint,orange,i/=1))
    enddo
    call panel_box(328,238,322,68,milk,paper,brown)
    call panel_box(341,246,202,35,steelc,ink,brown)
    call box(348,251,188,6,night)
    do i=0,5
       x=353+i*32
       call box(x,254,21,7,blue)
       call box(x+1,254,19,2,steelc)
    enddo
    call ribbon(358,650,256,26,4,10,paper)
    call box(340,254,40,37,ink)
    call box(338,252,36,41,brown)
    call box(338,254,33,37,slate)
    call box(369,256,3,32,peach)
    call box(372,254,11,39,night)
    call box(374,257,6,33,steelc)
    call box(378,258,2,31,frost)
    call lamp(561,255,ember)
    call lamp(576,255,teal)
    call lamp(591,255,mint)
    call unit(145,350,12,t,4,1)
    call proof_card(124,226)
    call soft(237,241,45,29,ink)
    call box(243,247,33,17,steelc)
    call box(242,244,32,10,paper)
    call box(254,244,9,10,ink)
    call box(242,244,10,3,milk)
    call box(264,244,10,3,milk)
    call flash(49,66,6,lemon)
    call pool(113,165,99,32,aqua,23)
    call flash(260,69,4,peach)
    call flash(285,142,6,ice)
    call keyboard(-24,274,21)
    call panel_box(412,303,246,21,steelc,deep,night)
    call pool(117,261,150,52,orange,49)
  end subroutine

  subroutine living_computer(t)
    integer t
    integer i,d,x,y,c,k,p,v
    ! A vanishing point behind the maintenance platform. The foreground
    ! traces and the two suspended transports frame the service aisle.
    do i=0,7
       call rack(i*83-7,0,t+i*70)
    enddo
    call pool(320,128,353,277,night,249)
    do i=1,19
       x=320+(-10+i)*23
       call line(320,159,x*2-320,0,blue)
    enddo
    do i=0,6
       call box(0,i*i*2,640,1,slate)
    enddo
    do d=-1,1,2
       do i=1,3
          x=320+d*(90+i*25)
          call panel_box(x-14,10*i,29,223,steelc,deep,night)
          do k=0,4
             y=135+16*k
             call box(x-9,y,19,12,ink)
             call leds(x-6,y+4,3,t+37*i+81*k,mint)
          enddo
          call box(x-5,30+i*13,11,88,teal)
          call box(x-3,30+i*13,7,88,ice)
       enddo
    enddo
    call pool(320,201,256,210,marine,243)
    call pool(320,219,142,98,aqua,132)
    call box(0,223,640,97,deep)
    do i=-10,10
       call line(320+i*18,223,320+63*i,319,blue)
    enddo
    do i=0,7
       call box(0,224+i*i*2,640,1,blue)
    enddo
    do d=-1,1,2
       x=320+d*254
       call instrument(x-80,6,t,1,steelc,blue,carbon,teal)
       call instrument(x-80,151,t,4,steelc,slate,ink,orange)
       call box(x-80,4,161,3,teal)
       call box(x+5,130,70,14,carbon)
       call leds(x+10,135,10,t,mint)
       call lamp(x-3,135,peach)
       call pool(x,61,91,91,marine,74)
       call disk(x-35,55,4,ice)
       call disk(x+36,55,4,ice)
       call box(x-77,142,155,8,ink)
       call box(x-68,144,136,2,orange)
       call pool(x,201,115,127,ember,71)
       do i=0,3
          call box(x-70+i*37,261,28,43,ink)
          call leds(x-68+i*37,266,5,t+39*i,mint)
       enddo
       call cable(x-63,-28,151,49,teal)
       call cable(x-95,-17,171,48,slate)
       ! Staggered copper lanes catch the reflected light from the core.
       do i=0,4
          c=merge(aqua,marine,mod(i,3)==1)
          k=320+d*(154+5*i);p=320+d*(113+5*i)
          v=193+6*i
          call box(k,73,1,v-72,c)
          call line(k,v,p,v+41,c)
          call line(p,v+41,320,v+41,c)
          call disk(k,v,3,ink)
          call disk(k,v,1,c)
          if(i==1)call glow(k,v,12,mint,94)
       enddo
       x=320+d*224
       call panel_box(x-100,277,200,83,steelc,carbon,night)
       call scope(x-47,286,94,34,t+d*21,mint,deep)
    enddo
    call pool(320,110,280,162,night,211)
    call plate(181,24)
    do d=-1,1,2
       do i=0,2
          x=320+d*(88+9*i)
          y=249+i*6
          call line(x,y,320+d*(120+12*i),319,teal)
          call line(x+d,y,320+d*(121+12*i),319,mint)
          call disk(x,y,2,ice)
       enddo
       do i=1,4
          x=320+d*(54+i*15)
          y=174+mod(i*29+13*d,54)
          call flash(x,y,1+mod(i,3),ice)
       enddo
    enddo
    call pool(320,241,100,91,ice,121)
    call unit(320,267,3,t,4,-1)
    call panel_box(222,267,196,72,milk,paper,brown)
    call panel_box(229,274,182,60,steelc,slate,ink)
    call box(237,279,166,29,ink)
    call center(320,286,'SYSTEM ONLINE',2,ice)
    do i=0,5
       call box(245+i*26,310,19,10,blue)
    enddo
    call lamp(209,259,orange)
    call lamp(431,259,orange)
    call card(273,226,2)
    call flash(252,211,5,lemon)
    call flash(383,207,5,ice)
  end subroutine
end module
