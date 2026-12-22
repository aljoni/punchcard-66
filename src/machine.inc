! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
!     One card deck (immutable until the next load). Tile indices are
!     zero based. World coordinates have 16 units per screen pixel.
      integer nroom,unitpx,tile,bw,bh,hw,hh
      parameter(nroom=12,unitpx=16,tile=256,bw=112,bh=224)
      parameter(hw=96,hh=256)
      integer room,deck(0:63,0:15),sx,sy,ex,ey,cx,cy,tx,ty
      integer nb,bx0(2),by0(2),padx(2),pady(2)
      integer nr,rx(2),ry(2),nl,lx(2),ly(2),lx2(2),ly2(2)
      integer lp(2),lw(2),nf,fx(3),fy(3),fy2(3)
      common /wiring/ room,deck,sx,sy,ex,ey,cx,cy,tx,ty
      common /wiring/ nb,bx0,by0,padx,pady,nr,rx,ry,nl,lx,ly,lx2,ly2
      common /wiring/ lp,lw,nf,fx,fy,fy2
      integer columns,wall,nd,dxwall(32),dywall(32),dwtype(32)
      common /extent/ columns,wall,nd,dxwall,dywall,dwtype
      character*24 label
      character*58 hint
      common /print/ label,hint
!     Live registers. Keep snapshot size and order in sync.
      integer nreg
      parameter(nreg=30)
      integer px,py,vx,vy,face,ground,hang,buffer,phase,tube
      integer bx(2),by(2),bv(2),plug(2),lit(2),ticks,dead
      integer won,stepno,spark,flash,jhold,trail,noise,contact
      common /cpu/ px,py,vx,vy,face,ground,hang,buffer,phase,tube
      common /cpu/ bx,by,bv,plug,lit,ticks,dead,won,stepno,spark,flash
      common /cpu/ jhold,trail,noise,contact
      integer falling(0:2)
      common /fallstate/ falling
      integer regs(nreg)
      equivalence(regs(1),px)
