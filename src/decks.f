C SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
C     Column numbers run 0..31. Row numbers denote the TOP of a
C     platform. bay arguments are start, exit, card, bonus tube.
      subroutine loadrm(number)
      use logic, only: unplug,wide_world,has_unit,has_prize,rails
      implicit none
      include 'machine.inc'
      integer number,i,j
      call unplug
      wide_world=.false.
      rails=.false.
      has_unit=.true.
      has_prize=.true.
      room=number
      columns=32
      wall=1+(room-1)/3
      nd=0
      do 20 j=0,15
      do 10 i=0,63
   10 deck(i,j)=0
   20 continue
      nb=0
      nr=0
      nl=0
      nf=0
      go to (101,102,103,104,105,106,107,108,109,110,111,112),room
      stop 'Invalid deck'

  101 label='COLD START'
      hint='ARROWS MOVE   SPACE JUMPS   TAKE THE CARD TO OUT'
      call bay(2,15,29,10,11,13,18,9)
      call row(0,6,15,1)
      call row(9,13,13,1)
      call row(16,21,12,1)
      call row(24,31,10,1)
      go to 200

  102 label='RETURN ADDRESS'
      hint='CARD POWERS A   TAP E TO SWAP A / B EVEN IN AIR'
      call bay(2,15,2,6,29,10,16,5)
      call row(0,9,15,1)
      call row(12,17,13,1)
      call row(20,24,12,1)
      call row(27,31,10,1)
      call row(21,24,8,2)
      call row(15,18,8,1)
      call row(9,12,6,3)
      call row(0,5,6,1)
      go to 200

  103 label='FLIP FLOP'
      hint='JUMP FIRST   THEN TAP E TO POWER THE NEXT RAIL'
      call bay(2,15,29,7,5,15,14,7)
      call row(0,6,15,1)
      call row(9,11,13,2)
      call row(14,16,11,3)
      call row(19,21,9,2)
      call row(24,26,10,3)
      call row(28,31,7,1)
      call row(12,14,7,2)
      go to 200

  104 label='CORE MEMORY'
      hint='PUSH THE CORE INTO THE SOCKET   HOLD Z TO REWIND'
      call bay(2,15,2,8,29,12,16,6)
      call row(0,23,15,1)
      call fuse(8,15,20,15)
      call row(26,31,12,1)
      call row(20,23,10,2)
      call row(14,17,9,1)
      call row(8,11,8,3)
      call row(0,5,8,1)
      go to 200

  105 label='CARRY BIT'
      hint='CORES LAND ON POWERED RAILS   LINE UP THE DROP'
      call bay(2,10,29,13,4,10,17,7)
      call row(0,11,10,1)
      call row(12,19,10,2)
      call row(12,22,15,1)
      call fuse(8,10,17,15)
      call row(24,26,13,3)
      call row(28,31,13,1)
      go to 200

  106 label='TAPE TRANSPORT'
      hint='RIDE THE SHUTTLE   JUMP THROUGH ITS UNDERSIDE'
      call bay(2,15,2,5,29,9,14,14)
      call row(0,5,15,1)
      call lift(6,14,20,14,168,4)
      call row(25,31,12,1)
      call lift(22,11,22,6,86,3)
      call row(26,31,9,2)
      call row(16,18,6,3)
      call row(10,12,7,2)
      call row(0,6,5,1)
      go to 200

  107 label='SHIFT REGISTER'
      hint='BELTS MOVE YOU AND CORES   PUSH ONTO THE GOLD SOCKET'
      call bay(2,14,29,5,9,14,24,10)
      call row(0,6,14,1)
      call row(7,18,14,4)
      call fuse(4,14,21,14)
      call row(19,23,14,1)
      call row(26,31,12,1)
      call row(21,23,9,2)
      call row(15,18,7,3)
      call row(20,22,4,1)
      call row(25,31,5,5)
      go to 200

  108 label='INTERLOCK'
      hint='TOUCH BOTH PURPLE RELAYS TO CUT THE RED BEAM'
      call bay(3,15,29,15,16,12,4,4)
      call row(0,7,15,1)
      call row(10,20,12,1)
      call row(23,31,15,1)
      call row(5,8,9,2)
      call row(0,4,6,1)
      call row(13,16,7,3)
      call row(21,24,9,2)
      call relay(2,6)
      call relay(23,9)
      call beam(26,3,15)
      go to 200

  109 label='EXCLUSIVE OR'
      hint='DROP THE FIRST CORE   GET BEHIND THE SECOND'
      call bay(2,11,29,9,5,11,3,6)
      call row(0,7,11,1)
      call row(8,15,11,2)
      call row(9,23,15,1)
      call row(18,24,11,3)
      call row(26,31,9,1)
      call row(1,4,8,3)
      call fuse(7,11,12,15)
      call fuse(20,15,16,15)
      go to 200

  110 label='BUS ARBITER'
      hint='USE THE LIFT TO REACH THE UPPER BUS   CHECK THE BEAM'
      call bay(2,15,29,6,16,14,29,10)
      call row(0,5,15,1)
      call row(13,18,14,1)
      call row(26,31,13,1)
      call lift(6,14,9,14,64,3)
      call lift(20,14,20,7,111,4)
      call row(12,15,8,2)
      call row(6,9,6,3)
      call row(0,3,6,1)
      call row(26,31,6,1)
      call relay(1,6)
      call relay(29,13)
      call beam(25,2,8)
      go to 200

  111 label='BUFFER OVERFLOW'
      hint='TIME THE DROP OFF THE TAPE   Z ROLLS BACK THE CLOCK'
      call bay(2,9,2,15,4,9,28,6)
      call row(0,5,9,1)
      call row(6,12,9,4)
      call row(13,22,9,2)
      call row(13,22,15,1)
      call row(23,25,12,3)
      call row(26,31,9,1)
      call row(0,6,15,1)
      call row(9,10,13,2)
      call fuse(5,9,18,15)
      call relay(29,9)
      call beam(7,10,16)
      go to 200

  112 label='MASTER CLOCK'
      hint='ALL CIRCUITS MUST BE LIVE TO RESTART THE MAINFRAME'
      call bay(2,10,2,5,4,10,16,4)
      call row(0,9,10,1)
      call row(10,16,10,2)
      call row(8,19,15,1)
      call row(22,31,15,1)
      call fuse(7,10,13,15)
      call fuse(26,15,29,15)
      call lift(20,14,20,7,110,3)
      call row(26,31,9,3)
      call relay(30,9)
      call row(14,16,6,2)
      call row(8,10,5,3)
      call row(0,5,5,1)
      call beam(6,2,9)
  200 call reset
      return
      end

      subroutine bay(a,b,c,d,e,f,g,h)
      implicit none
      include 'machine.inc'
      integer a,b,c,d,e,f,g,h
      sx=a*tile+128
      sy=b*tile
      ex=c*tile+128
      ey=d*tile
      cx=e*tile+128
      cy=f*tile-208
      tx=g*tile+128
      ty=h*tile-144
      return
      end

C     1 steel, 2 and 3 programmable A/B, 4 and 5 tape right/left.
      subroutine row(a,b,j,k)
      implicit none
      include 'machine.inc'
      integer a,b,j,k,i
      do 10 i=a,b
   10 deck(i,j)=k
      return
      end

      subroutine fuse(a,b,c,d)
      implicit none
      include 'machine.inc'
      integer a,b,c,d
      nb=nb+1
      bx0(nb)=a*tile+128
      by0(nb)=b*tile
      padx(nb)=c*tile+128
      pady(nb)=d*tile
      return
      end

      subroutine relay(a,b)
      implicit none
      include 'machine.inc'
      integer a,b
      nr=nr+1
      rx(nr)=a*tile+128
      ry(nr)=b*tile
      return
      end

      subroutine beam(a,b,c)
      implicit none
      include 'machine.inc'
      integer a,b,c
      nf=nf+1
      fx(nf)=a*tile+128
      fy(nf)=b*tile
      fy2(nf)=c*tile
      return
      end

      subroutine lift(a,b,c,d,p,w)
      implicit none
      include 'machine.inc'
      integer a,b,c,d,p,w
      nl=nl+1
      lx(nl)=a*tile
      ly(nl)=b*tile
      lx2(nl)=c*tile
      ly2(nl)=d*tile
      lp(nl)=p
      lw(nl)=w*tile
      return
      end
