C SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
C     Fixed point machine cycle, 60 Hz. Feet are the vertical origin.
C     Logic runs on its own synchronous tape beside the CPU.
      subroutine reset
      use logic, only: power_on
      implicit none
      include 'machine.inc'
      integer i
      do 10 i=1,nreg
   10 regs(i)=0
      falling=0
      px=sx
      py=sy
      ground=1
      face=1
      do 20 i=1,nb
      bx(i)=bx0(i)
   20 by(i)=by0(i)
      call power_on
      return
      end

      logical function ready()
      use logic, only: interlock,rack
      implicit none
      include 'machine.inc'
      integer i
      ready=.false.
      if(phase.eq.0.or..not.interlock.or.rack%bench) return
      do 10 i=1,nb
      if(plug(i).eq.0) return
   10 continue
      do 20 i=1,nr
      if(lit(i).eq.0) return
   20 continue
      ready=.true.
      return
      end

      logical function danger()
      implicit none
      include 'machine.inc'
      integer i
      danger=.true.
      do 10 i=1,nr
      if(lit(i).eq.0) return
   10 continue
      danger=.false.
      return
      end

      subroutine shuttle(i,t,x,y)
      use logic, only: wiring_map,bits,rack
      implicit none
      include 'machine.inc'
      integer i,t,x,y,k,s,m
C     A triangle wave with 15 ticks of dwell at each station.
      k=lp(i)+15
      s=t
      if(rack%n.gt.0) then
         m=wiring_map%motor(i)
         if(m.gt.0) then
            s=int(bits(m)/2)
            if(t.lt.ticks.and.btest(bits(m),0)) s=s+2*k-1
         endif
      endif
      k=min(lp(i),abs(mod(s,2*k)-k))
      x=lx(i)+(lx2(i)-lx(i))*k/lp(i)
      y=ly(i)+(ly2(i)-ly(i))*k/lp(i)
      return
      end

      logical function steel(k)
      implicit none
      integer k
      steel=k.eq.1.or.k.ge.4
      return
      end

C     Reject a box penetrating steel or another core. Index 0 is
C     the robot. The two colored rail sets are thin one-way surfaces.
      logical function solid(x,y,w,h,id)
      use logic,only: wide_world,edges,cell_of,material
      implicit none
      include 'machine.inc'
      integer x,y,w,h,id,i,j
      logical steel
      solid=.true.
      if(wide_world) then
         if(x-w.lt.edges(1)*tile.or.y-h.lt.edges(2)*tile) return
         if(x+w.gt.(edges(3)+1)*tile) return
      else
         if(x.lt.w.or.x.gt.columns*tile-w.or.y-h.lt.464) return
      endif
      do 20 j=cell_of(y-h),cell_of(y-1)
      do 10 i=cell_of(x-w),cell_of(x+w-1)
      if(steel(material(i,j))) return
   10 continue
   20 continue
      do 30 i=1,nb
      if(i.eq.id) go to 30
      if(iabs(x-bx(i)).ge.w+bw) go to 30
      if(y.gt.by(i)-bh.and.y-h.lt.by(i)) return
   30 continue
      if(id.eq.0) go to 40
      if(iabs(x-px).ge.w+hw) go to 40
      if(y.gt.py-hh.and.y-h.lt.py) return
   40 solid=.false.
      return
      end

C     Find the first support crossed in this downward sweep. Positive
C     ids 2 and 3 are moving; negative ids stand for a core.
      subroutine floor1(x,y,w,dy,id,base)
      use logic,only: cell_of,material,old_landing
      implicit none
      include 'machine.inc'
      integer x,y,w,dy,id,base,i,j,k,u,v,last
      logical steel,solid
      base=0
      if(dy.lt.0) return
      do 20 j=cell_of(y+255),cell_of(y+dy)
      do 10 i=cell_of(x-w),cell_of(x+w-1)
      k=material(i,j)
      if(.not.steel(k).and.(k.lt.2.or.k.ne.phase+1)) go to 10
      dy=j*tile-y
      base=1
      go to 25
   10 continue
   20 continue
   25 do 30 i=1,nb
      if(i.eq.id.or.iabs(x-bx(i)).ge.w+bw) go to 30
      k=by(i)-bh-y
      if(k.lt.0.or.k.gt.dy) go to 30
      base=-i
      dy=k
   30 continue
      if(id.ne.0) return
C     Machinery moves before the robot. Preserve the existing sweep
C     onto its new top (including descending lifts in Bus Arbiter).
C     Also catch a top that crossed the feet during the lift step.
C     X is already resolved. No tolerance, no pixel rounding.
      do 40 i=1,nl
      call shuttle(i,ticks,u,v)
      if(x+w.le.u.or.x-w.ge.u+lw(i)) go to 40
      k=v-y
      if(k.gt.dy) go to 40
      if(k.lt.0) then
         if(old_landing.or.ly(i).eq.ly2(i)) go to 40
         if(ground.eq.i+1.or.ticks.eq.0) go to 40
         call shuttle(i,ticks-1,u,last)
         if(last.lt.y) go to 40
         if(solid(x,v,w,hh,0)) go to 40
      endif
      base=i+1
      dy=k
   40 continue
      return
      end

      integer function belt(x,y)
      use logic,only: cell_of,material
      implicit none
      include 'machine.inc'
      integer x,y,k
      belt=0
      if(mod(y,tile).ne.0) return
      k=material(cell_of(x),cell_of(y))
      if(k.eq.4) belt=20
      if(k.eq.5) belt=-20
      return
      end

C     Move the two independent cores. A matching socket magnetically
C     catches a core; either core can operate either socket.
      subroutine cores
      use logic,only: wide_world,edges
      implicit none
      include 'machine.inc'
      integer i,j,k,d,base,belt
      logical solid
      do 40 i=1,nb
      if(plug(i).ne.0) go to 40
      d=belt(bx(i),by(i))
      if(solid(bx(i)+d,by(i),bw,bh,i)) d=0
      if(ground.ne.-i) go to 10
      if(solid(px+d,py,hw,hh,0)) d=0
      px=px+d
   10 bx(i)=bx(i)+d
      bv(i)=min(96,bv(i)+4)
      d=bv(i)
      call floor1(bx(i),by(i),bw,d,i,base)
      if(solid(bx(i),by(i)+d,bw,bh,i)) d=0
      by(i)=by(i)+d
      if(ground.eq.-i) py=py+d
      if(base.eq.0) go to 30
      bv(i)=0
      do 20 j=1,nb
      if(plug(3-i).eq.j) go to 20
      if(by(i).ne.pady(j)) go to 20
      if(iabs(bx(i)-padx(j)).gt.134) go to 20
      k=padx(j)
      if(solid(k,by(i),bw,bh,i)) k=bx(i)
      bx(i)=k
      plug(i)=j
      noise=5
      flash=12
   20 continue
   30 if(wide_world) then
         falling(i)=falling(i)+max(0,d)
         if(base.ne.0) falling(i)=0
         if(by(i).gt.(edges(4)+1)*tile+128.or.
     +      falling(i).gt.edges(5)*tile) dead=1
      else
         if(by(i).gt.4224) dead=1
      endif
   40 continue
      return
      end

C     Each axis is resolved independently, down to a sixteenth-pixel.
      subroutine across(dx)
      implicit none
      include 'machine.inc'
      integer dx,i,u,d,k
      logical solid
      if(dx.eq.0) return
      d=dx
      k=isign(1,d)
      do 20 i=1,nb
      if(plug(i).ne.0.or.bv(i).gt.0.or.ground.eq.0) go to 20
      if(py.le.by(i)-bh.or.py-hh.ge.by(i)) go to 20
      u=k*(bx(i)-px)-hw-bw
      if(u.lt.0.or.u.ge.iabs(dx)) go to 20
      d=k*min(16,iabs(dx))
      if(solid(bx(i)+d,by(i),bw,bh,i)) go to 20
      bx(i)=bx(i)+d
      vx=d
      contact=1
   20 continue
   30 if(.not.solid(px+d,py,hw,hh,0)) go to 40
      vx=0
      d=d-k
      if(d.ne.0) go to 30
   40 px=px+d
      if(ground.ne.0) stepno=stepno+iabs(d)
      return
      end

C     Input lines: direction -1/0/1, jump held, exchange pulse.
      subroutine cycle(dir,jump,swap)
      use logic, only: rack,clock_board,check_live,wide_world,
     +   edges,has_unit,has_prize
      implicit none
      include 'machine.inc'
      integer dir,jump,swap,i,u,v,a,b,d,k,base,belt
      logical solid,ready,danger
      noise=0
      if(dead.ne.0.or.won.ne.0) return
      flash=max(0,flash-1)
      trail=max(0,trail-1)
      contact=0
      if(rack%n.gt.0) call clock_board(swap)
      ticks=ticks+1
      if(rack%bench.and..not.has_unit) then
         call cores
         return
      endif
      if(swap.eq.0.or.phase.eq.0) go to 10
      phase=3-phase
      noise=3
      trail=10
   10 if(ground.lt.2) go to 20
      call shuttle(ground-1,ticks-1,u,v)
      call shuttle(ground-1,ticks,a,b)
      if(.not.solid(px+a-u,py+b-v,hw,hh,0)) then
         px=px+a-u
         py=py+b-v
      endif
   20 call cores
      if(jump.ne.0.and.jhold.eq.0) buffer=7
      jhold=jump
      if(ground.ne.0) hang=6
      if(dir.ne.0) face=dir
      k=5
      if(ground.ne.0) k=8
      vx=max(vx-k,min(vx+k,dir*32))
      d=vx
      if(ground.ne.0) d=d+belt(px,py)
      if(buffer.eq.0.or.hang.eq.0) go to 30
      vy=-80
      hang=0
      buffer=0
      noise=1
      ground=0
   30 hang=max(0,hang-1)
      buffer=max(0,buffer-1)
      if(jump.eq.0.and.vy.lt.-36) vy=-36
      call across(d)
      d=vy
      call floor1(px,py,hw,d,0,base)
   40 if(.not.solid(px,py+d,hw,hh,0)) go to 50
      if(d.eq.0) go to 50
      if(d.gt.0) base=1
      vy=0
      d=d-isign(1,d)
      go to 40
   50 py=py+d
      if(base.ne.0.and.ground.eq.0.and.vy.gt.48) noise=2
      ground=base
      vy=min(100,vy+4)
      if(base.ne.0) vy=0
      if(wide_world) then
         falling(0)=falling(0)+max(0,d)
         if(base.ne.0) falling(0)=0
         if(py.ge.(edges(4)+1)*tile+16.or.
     +      falling(0).gt.edges(5)*tile) dead=1
      else
         if(py.ge.4112) dead=1
      endif
      if(phase.ne.0) go to 60
      if(iabs(px-cx).lt.220.and.iabs(py-128-cy).lt.235) then
         phase=1
         noise=4
         trail=12
      endif
   60 if(tube.ne.0.or..not.has_prize) go to 70
      if(iabs(px-tx).lt.175.and.iabs(py-128-ty).lt.215) then
         tube=1
         noise=6
         spark=ticks
      endif
   70 do 80 i=1,nr
      if(lit(i).ne.0) go to 80
      if(iabs(px-rx(i)).gt.190.or.iabs(py-ry(i)).gt.215) go to 80
      lit(i)=1
      noise=5
      flash=12
   80 continue
      if(.not.danger()) go to 100
      do 90 i=1,nf
      if(iabs(px-fx(i)).gt.115) go to 90
      if(py.gt.fy(i).and.py-hh.lt.fy2(i)) dead=1
   90 continue
  100 if(rack%n.gt.0) call check_live
      if(dead.ne.0) noise=7
      if(.not.ready().or.dead.ne.0) return
      if(iabs(px-ex).gt.138.or.iabs(py-ey).gt.100) return
      won=1
      noise=8
      return
      end
