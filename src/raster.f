C SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
C     Pixel primitives write spans to column-major video memory.
      subroutine box(x,y,w,h,c)
      use glass, only: pic,sw,sh,dock_x,dock_y,classic
      implicit none
      include 'paint.inc'
      integer x,y,w,h,c,i,j,u,v
      if(.not.associated(pic)) pic=>classic
      u=max(x+dock_x,0)
      v=min(x+dock_x+w-1,sw-1)
      if(u.gt.v) return
      do 20 j=max(y+dock_y,0),min(y+dock_y+h-1,sh-1)
      do 10 i=u,v
   10 pic(i,j)=c
   20 continue
      return
      end

      subroutine dot(x,y,c)
      use glass, only: pic,sw,sh,dock_x,dock_y,classic
      implicit none
      include 'paint.inc'
      integer x,y,c
      if(.not.associated(pic)) pic=>classic
      if(x+dock_x.lt.0.or.x+dock_x.ge.sw) return
      if(y+dock_y.lt.0.or.y+dock_y.ge.sh) return
      pic(x+dock_x,y+dock_y)=c
      return
      end

      subroutine frame(x,y,w,h,c)
      implicit none
      integer x,y,w,h,c
      call box(x,y,w,1,c)
      call box(x,y+h-1,w,1,c)
      call box(x,y,1,h,c)
      call box(x+w-1,y,1,h,c)
      return
      end

      subroutine soft(x,y,w,h,c)
      implicit none
      integer x,y,w,h,c
      call box(x,y+1,w,h-2,c)
      call box(x+1,y,w-2,h,c)
      return
      end

      subroutine disk(x,y,r,c)
      implicit none
      integer x,y,r,c,i,j
      do 10 i=-r,r
      j=int(sqrt(real(r*r-i*i))+.35)
   10 call box(x-j,y+i,j*2+1,1,c)
      return
      end

      subroutine line(x,y,u,v,c)
      implicit none
      integer x,y,u,v,c,n,i
      n=max(iabs(x-u),iabs(y-v),1)
      do 10 i=0,n
   10 call dot(x+(u-x)*i/n,y+(v-y)*i/n,c)
      return
      end

C     Linear mix, f is the second ink's coverage out of 256.
      integer function mix(a,b,f)
      implicit none
      integer a,b,f,k,i,j
      mix=0
      do 10 k=0,16,8
      i=ibits(a,k,8)
      j=ibits(b,k,8)
   10 mix=mix+ishft((i*(256-f)+j*f)/256,k)
      return
      end

      subroutine glow(x,y,r,c,p)
      use glass, only: pic,sw,sh,dock_x,dock_y,classic
      implicit none
      include 'paint.inc'
      integer x,y,r,c,p,i,j,k,mix
      if(.not.associated(pic)) pic=>classic
      do 20 j=max(y-r,0),min(sh-1,y+r)
      do 10 i=max(x-r,0),min(sw-1,x+r)
      k=r*r-(i-x)**2-(j-y)**2
      if(k.gt.0) pic(i,j)=mix(pic(i,j),c,k*k/(r*r)*p/(r*r))
   10 continue
   20 continue
      return
      end

C     Column masks for a bespoke five by seven character generator.
      subroutine stamp(x,y,str,n,c)
      implicit none
      integer x,y,n,c,i,j,k,l,p,font(5,57)
      character*(*) str
      character*57 keys
      data keys
     1 /'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789.:/-+!?''<>[]=,*%_()@#'/
      data ((font(i,j),i=1,5),j=1,13) /
     1 126,9,9,9,126,127,73,73,73,54,62,65,65,65,34,
     2 127,65,65,65,62,127,73,73,73,65,127,9,9,9,1,
     3 62,65,73,73,122,127,8,8,8,127,65,65,127,65,65,
     4 32,64,65,65,63,127,8,20,34,65,127,64,64,64,64,
     5 127,2,12,2,127/
      data ((font(i,j),i=1,5),j=14,26) /
     1 127,2,12,16,127,62,65,65,65,62,127,9,9,9,6,
     2 62,65,81,33,94,127,9,25,41,70,38,73,73,73,50,
     3 1,1,127,1,1,63,64,64,64,63,31,32,64,32,31,
     4 127,32,24,32,127,99,20,8,20,99,7,8,112,8,7,
     5 97,81,73,69,67/
      data ((font(i,j),i=1,5),j=27,36) /
     1 62,81,73,69,62,0,66,127,64,0,98,81,73,73,70,
     2 34,65,73,73,54,24,20,18,127,16,39,69,69,69,57,
     3 62,73,73,73,50,1,113,9,5,3,54,73,73,73,54,
     4 38,73,73,73,62/
      data ((font(i,j),i=1,5),j=37,52) /
     1 0,96,96,0,0,0,54,54,0,0,96,16,8,4,3,
     2 8,8,8,8,8,8,8,62,8,8,0,0,95,0,0,
     3 2,1,81,9,6,0,4,3,0,0,8,20,34,65,0,
     4 0,65,34,20,8,0,127,65,65,0,0,65,65,127,0,
     5 20,20,20,20,20,0,64,48,0,0,20,8,62,8,20,
     6 99,19,8,100,99/
      data ((font(i,j),i=1,5),j=53,57) /
     1 64,64,64,64,64,0,28,34,65,0,0,65,34,28,0,
     2 62,65,93,85,30,20,127,20,127,20/
      do 30 i=1,len_trim(str)
      k=ichar(str(i:i))
      if(k.ge.97.and.k.le.122) k=k-32
      l=index(keys,char(k))
      if(l.eq.0) go to 30
      do 20 j=1,5
      p=font(j,l)
      do 10 k=0,6
      if(btest(p,k)) call box(x+(6*i+j-7)*n,y+k*n,n,n,c)
   10 continue
   20 continue
   30 continue
      return
      end

      subroutine center(x,y,str,n,c)
      implicit none
      integer x,y,n,c
      character*(*) str
      call stamp(x-(len_trim(str)*6-1)*n/2,y,str,n,c)
      return
      end
