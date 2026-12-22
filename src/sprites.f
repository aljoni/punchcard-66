C SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
C     One maintenance unit at any scale. Origin on the floor.
C     m=0 idle, 1 run, 2 airborne, 3 pushing, 4 victory.
      subroutine bot(x,y,s,d,m,t,g)
      implicit none
      include 'paint.inc'
      integer x,y,s,d,m,t,g,i,j,k,a,b,u,v,z
      integer h(0:16,0:21),color(0:9)
      character*17 face0(12),body(6)
      data face0 /
     1 '    333333333    ',
     2 '  3344444444433  ',
     3 ' 344444444444443 ',
     4 ' 344111111111143 ',
     5 '73311222222221137',
     6 '63312288822882136',
     7 '63312288822882136',
     8 '63312288822882136',
     9 ' 331122222222113 ',
     1 '  3311111111113  ',
     2 '   55555555555   ',
     3 '      22222      '/
      data body /
     1 '    777777777    ',
     2 '   67666666667   ',
     3 '   65661111466   ',
     4 '   65661881666   ',
     5 '   65551111555   ',
     6 '    222222222    '/
      color(0)=0
      color(1)=ink
      color(2)=blue
      color(3)=paper
      color(4)=milk
      color(5)=brown
      color(6)=orange
      color(7)=peach
      color(8)=g
      color(9)=sand
      a=0
      if(m.eq.1.or.m.eq.3) a=mod(t/5,4)
      b=0
      if(m.eq.0.and.mod(t/40,2).eq.1) b=1
      if(m.eq.1) b=mod(a,2)
      if(m.eq.4) b=mod(t/10,2)
      do 10 j=0,21
      do 10 i=0,16
   10 h(i,j)=0
      do 20 j=1,12
      do 20 i=1,17
      k=ichar(face0(j)(i:i))-48
      if(k.lt.0) k=0
      if(k.eq.8.and.mod(t,211).gt.203.and.j.ne.7) k=2
   20 h(i-1,j-1+b)=k
      do 30 j=1,6
      do 30 i=1,17
      k=ichar(body(j)(i:i))-48
      if(k.gt.0) h(i-1,j+11)=k
   30 continue
      do 40 k=-1,1,2
      u=8+3*k
      v=19
      if(a.eq.1.or.m.eq.2) u=u+2*k
      if(a.eq.3) u=u-k
      if(a.eq.1.and.k.lt.0.or.a.eq.3.and.k.gt.0) v=18
      if(m.eq.2.and.k.eq.1) v=17
      call soft(x+(u-10)*s,y-5*s,4*s,(v-16)*s,ink)
      call box(x+(u-9)*s,y-5*s,2*s,(v-17)*s,steelc)
      call box(x+(u-11)*s,y+(v-23)*s,6*s,4*s,ink)
      call box(x+(u-10)*s,y+(v-22)*s,4*s,2*s,sand)
      call box(x+(u-10)*s,y+(v-22)*s,4*s,s,milk)
   40 continue
      u=x-d*3*s
      v=y+(-22+b)*s
      call box(u-s,v-4*s,2*s,5*s,ink)
      call box(u-s,v-4*s,s,5*s,paper)
      call box(u-2*s,v-6*s,4*s,4*s,ink)
      call box(u-s,v-5*s,2*s,2*s,orange)
      call box(u-s,v-5*s,s,s,lemon)
      do 50 k=-1,1,2
      u=x+k*7*s
      v=y-6*s
      if(a.eq.1.or.a.eq.3) v=v+k*(a-2)*s
      if(m.eq.2.or.m.eq.4) v=v-4*s
      if(m.eq.3) v=y-8*s
      if(m.eq.3.and.k.eq.d) u=u+2*d*s
      call box(u-2*s,v-2*s,4*s,5*s,ink)
      call box(u-s,v-s,2*s,2*s,steelc)
      call box(u-s,v+s,3*s,2*s,paper)
      call box(u,v+s,s,2*s,ink)
   50 continue
C     Outline pass, then color pass. Keep the same silhouette at 1x.
      do 80 z=0,1
      do 70 j=0,17
      do 60 i=0,16
      k=h(i,j)
      if(k.eq.0) go to 60
      u=x+(i-8)*s*d-s/2
      v=y+(j-22)*s
      if(z.eq.0) call box(u-s,v-s,s*3,s*3,ink)
      if(z.eq.1) call box(u,v,s,s,color(k))
   60 continue
   70 continue
   80 continue
      return
      end

      subroutine card(x,y,s)
      implicit none
      include 'paint.inc'
      integer x,y,s,i,j
      call soft(x-9*s,y-6*s,18*s,12*s,ink)
      call box(x-8*s,y-5*s,16*s,10*s,gold)
      call box(x-8*s,y-5*s,16*s,s,lemon)
      call box(x-8*s,y+4*s,16*s,s,rust)
      call box(x+6*s,y-5*s,2*s,s,ink)
      call box(x+7*s,y-4*s,s,s,ink)
      call box(x-7*s,y-3*s,9*s,s,milk)
      do 10 j=0,1
      do 10 i=0,6
      if(mod(i*i+j*7,5).lt.3)
     1 call box(x+(i*2-7)*s,y+(j*2-1)*s,s,2*s,brown)
   10 continue
      return
      end

      subroutine valve(x,y)
      implicit none
      include 'paint.inc'
      integer x,y
      call soft(x-5,y-8,11,14,ink)
      call soft(x-4,y-7,9,12,peach)
      call soft(x-3,y-6,7,11,brown)
      call box(x-2,y-4,1,6,lemon)
      call box(x+2,y-4,1,6,lemon)
      call box(x-1,y+2,3,1,gold)
      call box(x-2,y-6,2,1,milk)
      call box(x-4,y+4,9,2,steelc)
      call box(x-3,y+4,6,1,frost)
      call box(x-2,y+6,1,2,paper)
      call box(x+2,y+6,1,2,paper)
      return
      end

      subroutine glint(x,y,n,c)
      implicit none
      integer x,y,n,c
      call box(x-n,y,n*2+1,1,c)
      call box(x,y-n,1,n*2+1,c)
      if(n.ge.3) call box(x-1,y-1,3,3,c)
      return
      end

C     Free-spinning six-spoke tape drive, scaled for the back wall
C     or for the much brighter title cabinet.
      subroutine reel(x,y,r,t,d,hi,mid,lo)
      implicit none
      include 'paint.inc'
      integer x,y,r,t,d,hi,mid,lo,i,j,k
      real a
      call disk(x,y+2,r+2,ink)
      call disk(x,y,r,mid)
      call disk(x,y-1,r-1,hi)
      call disk(x,y,r-2,mid)
      call disk(x,y,r*8/10,lo)
      do 10 i=0,5
      a=1.04719755*i+real(t*d)*.013
      do 10 j=0,r*8/10
      k=max(1,r/11)
      call disk(x+nint(cos(a)*j),y+nint(sin(a)*j),k,mid)
   10 continue
      call disk(x,y,r/3,hi)
      call disk(x,y,r/4,lo)
      call disk(x,y,r/7,mid)
      return
      end
