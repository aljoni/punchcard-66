! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! Physical cards have stable serials. Device order also determines tie breaks.
module layouts
  use panel
  implicit none
  integer,parameter :: capacity=max_parts,flag_part=19,max_bays=12,max_ticks=36000
  integer,parameter :: robot=6,outlet=7,punch=8,bonus=9,core=10,socket=11,switch=12,laser=13,car=14
  integer,parameter :: quota(19)=[max_parts,max_parts,max_parts,max_parts,max_parts,1,1,1,1,2,2,2,3,2,16,16,0,0,max_parts]
  integer,parameter :: ud(4)=[1,0,-1,0],vd(4)=[0,-1,0,1]
  character(13),parameter :: part(19)=[character(13)::'STEEL','RAIL A','RAIL B','TAPE RIGHT','TAPE LEFT',&
      'UNIT 06','OUT DOOR','KEY CARD','VACUUM TUBE','MAGNET CORE','SOCKET','RELAY','BEAM','SHUTTLE','PILOT LAMP',&
      'REEL','','','CHECKPOINT']
  character(62),parameter :: tip(19)=[character(62)::&
      'DRAG TO BUILD A PLATFORM. DOUBLE CLICK TO SELECT A ROW.',&
      'THE CARD POWERS A. JUMP THROUGH FROM BELOW.', 'PRESS E WITH THE CARD TO CHANGE FROM A TO B.',&
      'CARRIES UNIT 06 AND CORES TO THE RIGHT.', 'CARRIES UNIT 06 AND CORES TO THE LEFT.',&
      'THE START. PLACE ONE ON A SOLID FLOOR.', 'NEEDS A CARD, ALL RELAYS AND ALL CORES PARKED.',&
      'COLLECT THIS TO POWER A AND UNLOCK THE DOOR.', 'OPTIONAL. BRING THIS THROUGH OUT FOR A PERFECT RUN.',&
      'PUSH FROM THE SIDE OR DROP FROM A RAIL.', 'CATCHES ANY CORE. ADD ONE SOCKET PER CORE.',&
      'TOUCH ALL RELAYS TO SWITCH OFF EVERY BEAM.', 'LIVE UNTIL ALL RELAYS LIGHT UP. ADD A RELAY TOO.',&
      'RIDES BETWEEN THE DOTS. SET WIDTH, DIRECTION AND TIME.', 'A LITTLE LIGHT FOR THE BACK WALL.',&
      'A SPINNING TAPE REEL. NO COLLISION.',&
      '','','LAND HERE TO BANK THE WORLD. DEATH RETURNS YOU TO THIS FLAG.']
  type caption
     character(48) :: name='UNTITLED',author='',tags=''
     character(120) :: note=''
     integer :: rating=1
  end type
  type component
     integer :: serial=0,k=0,x=0,y=0,w=1,d=1,travel=0,duration=90
  end type
  type landmark
     integer :: x=0,y=0,x2=0,y2=0,id=0
     character(24) :: name=''
  end type
  type layout
     type(caption) :: info
     integer :: width=32,style=1,serial=1,n=0
     type(component),allocatable :: obj(:)
     type(landmark),allocatable :: notes(:)
     type(patch) :: wiring
  end type
  type input_run
     character(:),allocatable :: keys
     integer :: prize=0
     logical :: rechecked=.false.
     type(handling),allocatable :: events(:)
     logical :: legacy_lift=.false.
  end type
  type page
     type(layout) :: plan
     type(input_run) :: solution,personal,computer
     integer :: best=0,found=0
  end type
  type volume
     logical :: collection=.false.
     integer :: n=1,resume=1
     type(caption) :: info
     type(page) :: bays(max_bays)
  end type
contains
  function num(n) result(t)
    integer n
    character(:),allocatable :: t
    character(16) buf
    write(buf,'(i0)') n
    t=trim(buf)
  end function
  integer function locate(b,x,y)
    type(layout) b
    integer x,y,i
    locate=0
    do i=b%n,1,-1
       associate(p=>b%obj(i))
         if(x<p%x.or.y<p%y) cycle
         if(x>=p%x+merge(1,p%w,p%k==laser).or.y>=p%y+merge(p%w,1,p%k==laser)) cycle
         locate=i
         return
       end associate
    enddo
  end function
  logical function same_game(a,b)
    ! Compare the ordered simulation inputs, ignoring captions, cabinet
    ! finish, editor serials and wall ornaments. No hash-based equality.
    type(layout),intent(in) :: a,b
    integer i,j
    same_game=.false.
    if(a%width/=b%width) return
    if(.not.same_patch(a%wiring,b%wiring)) return
    j=0
    do i=1,a%n
       if(a%obj(i)%k>car.and.a%obj(i)%k/=flag_part) cycle
       do
          j=j+1
          if(j>b%n) return
          if(b%obj(j)%k<=car.or.b%obj(j)%k==flag_part) exit
       enddo
       associate(p=>a%obj(i),q=>b%obj(j))
         if(p%k/=q%k.or.p%x/=q%x.or.p%y/=q%y.or.p%w/=q%w.or.p%d/=q%d.or.&
              p%travel/=q%travel.or.p%duration/=q%duration) return
       end associate
    enddo
    same_game=.true.
    if(j<b%n)same_game=all(b%obj(j+1:b%n)%k>car.and.b%obj(j+1:b%n)%k/=flag_part)
  end function
  integer function note_count(b)
    type(layout),intent(in)::b
    note_count=0
    if(allocated(b%notes))note_count=size(b%notes)
  end function
  logical function reserve_parts(b,n)
    type(layout)::b
    integer n,k,stat
    type(component),allocatable :: fresh(:)
    reserve_parts=.false.
    if(n<0.or.n>part_limit)return
    k=0
    if(allocated(b%obj))k=size(b%obj)
    if(n>k.or.k==0)then
       allocate(fresh(min(part_limit,max(n,32,k+k/2))),stat=stat)
       if(stat/=0)return
       if(b%n>0)fresh(:b%n)=b%obj(:b%n)
       call move_alloc(fresh,b%obj)
    endif
    reserve_parts=.true.
  end function
  logical function fits(p,width,wide)
    type(component) p
    integer width
    logical,optional::wide
    logical large
    large=.false.
    if(present(wide))large=wide
    fits=.false.
    if(p%k<1.or.(p%k>16.and..not.(large.and.p%k==flag_part)))return
    if(.not.within(p%x,p%y))return
    if(.not.large.and.(p%x<0.or.p%x>=width.or.p%y<2.or.p%y>15))return
    if(p%w<1.or.p%w>14.or.p%d<1.or.p%d>4.or.p%travel<0.or.p%travel>40) return
    if(p%duration<15.or.p%duration>600) return
    if(p%k==car) then
       if(p%w>8.or.p%travel==0.or.p%duration<p%travel*4) return
       if(.not.within(p%x+ud(p%d)*p%travel,p%y+vd(p%d)*p%travel))return
       if(max(p%x,p%x+ud(p%d)*p%travel)+p%w-1>horizon)return
       if(.not.large)then
          if(p%x+p%w>width.or.p%x+ud(p%d)*p%travel<0.or.p%x+ud(p%d)*p%travel+p%w>width) return
          if(p%y+vd(p%d)*p%travel<3.or.p%y+vd(p%d)*p%travel>15.or.p%y<3) return
       endif
    else
       if(p%d/=1.or.p%travel/=0.or.p%duration/=90) return
       if(p%k==laser) then
          if(p%y+p%w>merge(horizon+1,16,large)) return
       else
          if(p%w/=1) return
          if(.not.large.and.p%k>=robot.and.p%k<=switch.and.p%y>14) return
       endif
    endif
    fits=.true.
  end function
  ! This check also applies to drafts. Never project unsafe counts into COMMON.
  logical function safe_layout(b)
    type(layout) b
    integer i,j,used(19)
    type(cell_map) ids,devices
    safe_layout=.false.
    if(b%width<32.or.b%width>64.or.b%style<1.or.b%style>4.or.b%n<0.or.b%n>capacity) return
    if(b%serial<1.or.b%serial>99999999.or.b%n>part_limit)return
    if(b%n>0)then
       if(.not.allocated(b%obj))return
       if(size(b%obj)<b%n)return
    endif
    if(.not.b%wiring%wide.and.b%n>944)return
    if(.not.prepare(ids,b%n))return
    if(note_count(b)>4096)return
    if(.not.safe_patch(b%wiring,b%width))return
    if(note_count(b)>0)then
       if(.not.b%wiring%wide)return
       if(.not.prepare(devices,b%wiring%n))return
       do j=1,b%wiring%n
          call assign_cell(devices,b%wiring%c(j)%id,0,j)
       enddo
    endif
    do j=1,note_count(b)
       associate(m=>b%notes(j))
         if(.not.within(m%x,m%y).or..not.within(m%x2,m%y2))return
         if(m%id<0.or.m%id>=b%wiring%serial.or.len_trim(m%name)==0)return
         if(m%id/=0.and.query(devices,m%id,0)==0)return
       end associate
    enddo
    used=0
    do i=1,b%n
       associate(p=>b%obj(i))
         if(.not.fits(p,b%width,b%wiring%wide)) return
         if(p%serial<1.or.p%serial>=b%serial) return
         if(query(ids,p%serial,0)/=0)return
         call assign_cell(ids,p%serial,0,1)
         used(p%k)=used(p%k)+1
       end associate
    enddo
    safe_layout=all(used<=quota)
  end function
  function fault(b) result(msg)
    type(layout) b
    character(62) msg
    integer i,j,used(19),x,y,k
    type(cell_map)grid
    msg='MOVE THE PART OR ITS PATH INSIDE THE BAY'
    if(.not.safe_layout(b)) return
    msg='LOW MEMORY / CLOSE OTHER PROGRAMS'
    if(.not.prepare(grid,b%n+42))return
    used=0
    do i=1,b%n
       associate(p=>b%obj(i))
         k=p%k; used(k)=used(k)+1
         if(k>car.and.k/=flag_part) cycle
         if(b%wiring%wide)then
            msg='MOVE PARTS INSIDE THE FENCE OR CLEAR IT ON THE MAP'
            associate(f=>b%wiring%bounds)
              if(p%x<f(1).or.p%y<f(2).or.p%x>f(3).or.p%y>f(4))return
              x=p%x+ud(p%d)*p%travel;y=p%y+vd(p%d)*p%travel
              if(x<f(1).or.y<f(2))return
              if(max(x,p%x)+merge(0,p%w-1,k==laser)>f(3).or.y+merge(p%w-1,0,k==laser)>f(4))return
            end associate
         endif
         do j=0,p%w-1
            x=p%x+merge(0,j,k==laser); y=p%y+merge(j,0,k==laser)
            msg='MOVE OVERLAPPING PARTS AT '//num(x+1)//' / '//num(y+1)
            if(query(grid,x,y)/=0) then
               if(k==robot.or.query(grid,x,y)==robot) msg='MOVE UNIT 06 OUT OF THE OBSTRUCTION'
               return
            endif
            call assign_cell(grid,x,y,k)
         enddo
       end associate
    enddo
    do i=1,b%wiring%n
       associate(p=>b%wiring%c(i))
         if(.not.b%wiring%wide.and.(p%x>=b%width.or.p%y>15)) cycle
         k=query(grid,p%x,p%y)
         msg='PUT THE MOTOR ON THE SHUTTLE START TILE'
         if(p%k==g_lift.and.k/=car)return
         msg='MOVE THE DRIVEN TILE OFF EXISTING MACHINERY'
         if(any(p%k==[g_floor,g_bridge,g_door,g_belt]).and.k/=0) return
       end associate
    enddo
    if(b%wiring%bench) then
       msg=''; return
    endif
    msg='PLACE UNIT 06 ON A FLOOR'; if(used(robot)==0) return
    msg='PLACE AN OUT DOOR'; if(used(outlet)==0) return
    msg='ADD A KEY CARD'; if(used(punch)==0) return
    msg='ADD ONE SOCKET FOR EACH CORE'; if(used(core)/=used(socket)) return
    msg='ADD A RELAY TO CONTROL THE BEAM'; if(used(laser)>0.and.used(switch)==0) return
    do i=1,b%n
       associate(p=>b%obj(i))
         if(p%k/=robot.and.p%k/=flag_part) cycle
         k=query(grid,p%x,p%y+1)
         if(p%k==flag_part)then
            msg='PUT STEEL OR TAPE UNDER THE CHECKPOINT'
            if(k/=1.and.k/=4.and.k/=5)return
            cycle
         endif
         msg='PLACE STEEL OR TAPE UNDER UNIT 06'
         if(k/=1.and.k/=4.and.k/=5) return
         do j=1,b%n
            associate(q=>b%obj(j))
              if(q%k/=car) cycle
              if(p%y==q%y+vd(q%d)*q%travel.and.p%x>=q%x+ud(q%d)*q%travel.and.&
                 p%x<q%x+ud(q%d)*q%travel+q%w) then
                 msg='MOVE THE SHUTTLE END AWAY FROM UNIT 06'; return
              endif
            end associate
         enddo
       end associate
    enddo
    msg=''
  end function
  subroutine add_part(b,p)
    type(layout) b
    type(component) p
    if(b%serial>=99999999.or..not.reserve_parts(b,b%n+1))return
    b%n=b%n+1; b%obj(b%n)=p; b%obj(b%n)%serial=b%serial; b%serial=b%serial+1
  end subroutine
  subroutine template(b,id)
    type(layout),intent(out) :: b
    integer id,x,y,i,d,s
    call loadrm(id)
    b%info%name=label; b%info%note=hint; b%style=wall
    do y=2,15
       do x=0,31
          if(deck(x,y)>0) call add_part(b,component(0,deck(x,y),x,y))
       enddo
    enddo
    call add_part(b,component(0,robot,sx/tile,sy/tile-1))
    call add_part(b,component(0,outlet,ex/tile,ey/tile-1))
    call add_part(b,component(0,punch,cx/tile,cy/tile))
    call add_part(b,component(0,bonus,tx/tile,ty/tile))
    do i=1,nb
       call add_part(b,component(0,core,bx0(i)/tile,by0(i)/tile-1))
       call add_part(b,component(0,socket,padx(i)/tile,pady(i)/tile-1))
    enddo
    do i=1,nr
       call add_part(b,component(0,switch,rx(i)/tile,ry(i)/tile-1))
    enddo
    do i=1,nf
       call add_part(b,component(0,laser,fx(i)/tile,fy(i)/tile,(fy2(i)-fy(i))/tile))
    enddo
    do i=1,nl
       d=merge(1,2,lx(i)/=lx2(i))
       s=(abs(lx(i)-lx2(i))+abs(ly(i)-ly2(i)))/tile
       call add_part(b,component(0,car,lx(i)/tile,ly(i)/tile,lw(i)/tile,d,s,lp(i)))
    enddo
  end subroutine
  subroutine install_layout(b)
    ! Safe layouts only. Off-screen sentinels allow the same renderer to preview incomplete drafts.
    type(layout) b
    integer i,x,y,ns
    wide_world=b%wiring%wide; edges=b%wiring%bounds
    has_unit=.false.;has_prize=.false.;rails=.false.
    if(wide_world)then
       memory_error=.true.
       if(.not.prepare(terrain,b%n+b%wiring%n))return
       i=0
       if(b%n>0)i=count(b%obj(:b%n)%k==flag_part)
       if(.not.prepare(flags,i))return
    endif
    columns=b%width; wall=b%style; room=0; label=b%info%name; hint=''
    deck=0; nb=0; nr=0; nl=0; nf=0; nd=0; ns=0
    sx=merge(absent,-4096,wide_world); ex=sx; cx=sx; tx=sx; sy=0; ey=0; cy=0; ty=0; padx=sx; pady=0
    do i=1,b%n
       associate(p=>b%obj(i))
         x=p%x*tile+128; y=(p%y+1)*tile
         select case(p%k)
         case(1:5)
            call write_tile(p%x,p%y,p%k)
            if(p%k==2.or.p%k==3)rails=.true.
         case(flag_part)
            call assign_cell(flags,p%x,p%y,p%serial)
         case(robot)
            has_unit=.true.;sx=x; sy=y
         case(outlet)
            ex=x; ey=y
         case(punch)
            cx=x; cy=y-208
         case(bonus)
            has_prize=.true.;tx=x; ty=y-144
         case(core)
            nb=nb+1; bx0(nb)=x; by0(nb)=y
         case(socket)
            ns=ns+1; padx(ns)=x; pady(ns)=y
         case(switch)
            call relay(p%x,p%y+1)
         case(laser)
            call beam(p%x,p%y,p%y+p%w)
         case(car)
            call lift(p%x,p%y,p%x+ud(p%d)*p%travel,p%y+vd(p%d)*p%travel,p%duration,p%w)
         case(15:16)
            nd=nd+1; dxwall(nd)=p%x; dywall(nd)=p%y; dwtype(nd)=p%k
         end select
       end associate
    enddo
    if(b%wiring%n>0) hint=b%info%note
    call mount(b%wiring)
    if(.not.memory_error)call reset
  end subroutine
end module
