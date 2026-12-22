! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
module editor
  use proofs
  use projects
  implicit none
  integer,parameter :: undo_limit=128,canvas_x=8,canvas_y=46
  integer,parameter :: select_tool=0,eraser=17,picker=18
  type snapshot
     type(layout) :: b
     type(input_run) :: human,machine,mine
     integer :: best=0,found=0
     logical,allocatable :: picked(:)
     logical,allocatable :: marks(:)
  end type
  type(snapshot),save :: history(0:undo_limit),before
  type(layout),pointer :: board=>null()
  type(layout) :: clipboard
  integer :: level_undo=0,last_undo=0,tool=1,gx=2,gy=14,zoom=12,panx=0,pany=2
  integer :: drag=0,ax=0,ay=0,lastx=0,lasty=0,mx=-1,my=-1,pan_from=0,pan_top=0
  integer :: tutorial=0,guide_page=1,hover_x=0,hover_y=0
  logical :: marks(capacity)=.false.,grid_on=.true.,diagram=.false.,bad_drop=.false.,pointing=.false.
  logical :: from_here=.false.,patching_mode=.false.
  logical,allocatable :: chosen(:)
  type(cell_map) :: device_cells,parts_at
  integer :: occupied_regions=0
  character(62) :: editor_issue=''
contains
  ! The last object in drawing order owns the hit, as in locate().
  logical function part_index(b,map,extra)
    type(layout) b
    type(cell_map) map
    integer extra,i,j
    part_index=prepare(map,b%n+extra+56)
    if(.not.part_index)return
    do i=1,b%n
       associate(p=>b%obj(i))
         do j=0,p%w-1
            call assign_cell(map,p%x+merge(0,j,p%k==laser),p%y+merge(j,0,p%k==laser),i)
         enddo
       end associate
    enddo
  end function
  subroutine count_regions
    type(cell_map) blocks
    integer i
    occupied_regions=-1
    if(.not.prepare(blocks,board%n+board%wiring%n))return
    do i=1,board%n
       associate(p=>board%obj(i))
         call assign_cell(blocks,shifta(p%x,5),shifta(p%y,5),1)
       end associate
    enddo
    do i=1,board%wiring%n
       associate(p=>board%wiring%c(i))
         call assign_cell(blocks,shifta(p%x,5),shifta(p%y,5),1)
       end associate
    enddo
    occupied_regions=count(blocks%value/=0)
  end subroutine
  ! Cache the immutable desk between edits. Running, replay, solver and library
  ! mounts all invalidate it. A stroke may change between two paint calls.
  subroutine prepare_desk
    integer i
    if(preview_valid.and.drag==0)return
    call install_layout(board)
    if(memory_error)return
    editor_issue=fault(board)
    if(.not.part_index(board,parts_at,0))return
    if(.not.prepare(device_cells,board%wiring%n))return
    do i=1,board%wiring%n
       associate(p=>board%wiring%c(i))
         call assign_cell(device_cells,p%x,p%y,i)
       end associate
    enddo
    preview_valid=drag==0
  end subroutine
  integer function at_device(x,y)
    integer x,y
    if(preview_valid.and.drag==0)then
       at_device=query(device_cells,x,y)
    else
       at_device=cell(board%wiring,x,y)
    endif
  end function
  subroutine save_state(state)
    type(snapshot) state
    state%b=board; state%marks=marks(:board%n); state%picked=chosen(:board%wiring%n)
    state%human=sheet%solution; state%machine=sheet%computer; state%mine=sheet%personal
    state%best=sheet%best; state%found=sheet%found
  end subroutine
  subroutine restore(state)
    type(snapshot) state
    preview_valid=.false.
    occupied_regions=-1
    board=state%b; marks=.false.; marks(:board%n)=state%marks; chosen=.false.
    chosen(:board%wiring%n)=state%picked
  end subroutine
  subroutine clamp_camera
    integer width,height
    if(board%wiring%wide)then
       gx=max(-horizon,min(horizon,gx));gy=max(-horizon,min(horizon,gy))
       panx=max(-horizon-cw/zoom,min(horizon,panx))
       pany=max(-horizon-chh/zoom,min(horizon,pany))
       return
    endif
    width=board%width; height=14
    if(patching_mode) then
       width=patch_width(board%wiring,width); height=board%wiring%rows
    endif
    panx=max(0,min(panx,width-cw/zoom))
    pany=max(2,min(pany,height+2-chh/zoom))
    gx=min(width-1,max(0,gx)); gy=min(height+1,max(2,gy))
  end subroutine
  subroutine reveal
    panx=min(gx,max(gx+1-cw/zoom,panx))
    pany=min(gy,max(gy+1-chh/zoom,pany))
    call clamp_camera
  end subroutine
  subroutine fit_sheet
    integer w,h
    w=board%width; h=14
    if(patching_mode)then
       w=patch_width(board%wiring,w); h=board%wiring%rows
    endif
    zoom=12*max(1,min(cw/w,chh/h)/12)
    panx=0; pany=2
  end subroutine
  subroutine set_zoom(change)
    integer change,z
    z=zoom; zoom=min(96,max(12,min(max(24,12*(chh/168+1)),zoom+merge(12,-12,change>0))))
    if(change==0) zoom=z
    panx=gx-(gx-panx)*z/zoom; pany=gy-(gy-pany)*z/zoom
    call clamp_camera
  end subroutine
  subroutine release_history
    integer i
    do i=0,last_undo
       history(i)=snapshot()
       if(allocated(history(i)%picked)) deallocate(history(i)%picked)
    enddo
  end subroutine
  integer function owned_bytes(r)
    type(patch) r
    owned_bytes=stock_size(r)
    if(allocated(r%c)) owned_bytes=owned_bytes+36*size(r%c)
    if(allocated(r%l)) owned_bytes=owned_bytes+24*size(r%l)
  end function
  subroutine prune_undo
    integer i,total,k
    total=0
    do i=level_undo,0,-1
       total=total+owned_bytes(history(i)%b%wiring)+80*note_count(history(i)%b)
       if(allocated(history(i)%b%obj))total=total+36*size(history(i)%b%obj)
       if(i>=level_undo-1.or.total<=96*1048576) cycle
       k=i+1
       call shift_history(k)
       exit
    enddo
  end subroutine
  subroutine shift_history(k)
    integer k,i
    do i=k,level_undo
       history(i-k)=history(i)
    enddo
    do i=level_undo-k+1,level_undo
       history(i)=snapshot()
    enddo
    level_undo=level_undo-k; last_undo=level_undo
  end subroutine
  subroutine setup_board
    integer i
    occupied_regions=-1
    preview_valid=.false.
    call new_checks
    sheet=>job%bays(1); board=>sheet%plan
    if(.not.reserve_parts(board,board%n))call tell('LOW MEMORY / SAVE A COPY')
    if(.not.allocated(chosen)) allocate(chosen(chip_limit))
    call release_history
    chosen=.false.; patching_mode=board%wiring%bench.or.board%wiring%n>0
    marks=.false.; level_undo=0; last_undo=0; drag=0; zoom=12; panx=0; pany=2
    gx=2; gy=14; tool=1; tutorial=0; bad_drop=.false.; pointing=.false.
    ! A newly opened remote sheet should show something its author placed.
    if(board%wiring%wide.and.(board%n>0.or.board%wiring%n>0))then
       i=findloc(board%obj(:board%n)%k,robot,dim=1)
       if(i>0.or.board%wiring%n==0)then
          i=max(1,i);gx=board%obj(i)%x;gy=board%obj(i)%y
       else
          gx=board%wiring%c(1)%x;gy=board%wiring%c(1)%y
       endif
       if(gx<0.or.gx>31.or.gy<2.or.gy>15)then
          panx=gx-8;pany=gy-7
       endif
    endif
    call save_state(history(0))
    call show_screen(workbench)
  end subroutine
  subroutine edit_begin
    preview_valid=.false.
    call save_state(before)
    bad_drop=.false.
  end subroutine
  subroutine commit_edit(physical)
    logical physical
    integer j,i
    type(cell_map) devices
    preview_valid=.false.
    if(physical.and.(note_count(board)>0.or.allocated(board%wiring%stock)))then
       if(.not.prepare(devices,board%wiring%n))then
          call restore(before);call tell('LOW MEMORY / EDIT CANCELLED');return
       endif
       do j=1,board%wiring%n
          call assign_cell(devices,board%wiring%c(j)%id,0,j)
       enddo
       associate(r=>board%wiring)
         if(allocated(r%stock))then
            i=0
            do j=1,size(r%stock)
               if(r%stock(j)%owner/=0.and.query(devices,r%stock(j)%owner,0)==0)cycle
               i=i+1
               if(i/=j)r%stock(i)=r%stock(j)
            enddo
            if(i<size(r%stock))r%stock=r%stock(:i)
            if(i==0)deallocate(r%stock)
         endif
       end associate
       do j=1,note_count(board)
          associate(m=>board%notes(j))
            if(m%id==0)cycle
            i=query(devices,m%id,0)
            if(i==0)then
               m%id=0 ! Keep a bookmark at the last position of a removed part.
            else
               m%x=board%wiring%c(i)%x;m%y=board%wiring%c(i)%y;m%x2=m%x;m%y2=m%y
            endif
          end associate
       enddo
    endif
    if(.not.safe_layout(board)) then
       call restore(before)
       call tell('PART LIMIT OR PATH OUT OF RANGE')
       return
    endif
    do j=level_undo+1,last_undo
       history(j)%b%wiring=patch()
    enddo
    history(level_undo)=before
    if(level_undo==undo_limit) then
       call shift_history(1)
    endif
    level_undo=level_undo+1; last_undo=level_undo
    if(physical.and..not.same_game(before%b,board)) call invalidate
    occupied_regions=-1
    call save_state(history(level_undo))
    call prune_undo
    call changed
    editor_sound=9
  end subroutine
  subroutine undo(delta)
    integer delta
    logical physical
    if(drag/=0.or.level_undo+delta<0.or.level_undo+delta>last_undo) return
    call save_state(history(level_undo))
    level_undo=level_undo+delta
    physical=.not.same_game(board,history(level_undo)%b)
    call restore(history(level_undo))
    call clamp_camera
    if(physical) then
       call invalidate
       associate(h=>history(level_undo))
         sheet%solution=h%human; sheet%computer=h%machine; sheet%personal=h%mine
         sheet%best=h%best; sheet%found=h%found
         if(allocated(h%human%keys).or.allocated(h%machine%keys)) recheck_delay=0
       end associate
    endif
    call changed
    editor_sound=11
  end subroutine
  subroutine strip(b,index_no)
    type(layout) b
    integer index_no
    if(index_no<1.or.index_no>b%n) return
    b%obj(index_no:b%n-1)=b%obj(index_no+1:b%n)
    b%n=b%n-1
  end subroutine
  subroutine cut_marks
    integer i,j
    if(.not.any(marks)) return
    call edit_begin
    j=0
    do i=1,board%n
       if(marks(i))cycle
       j=j+1
       if(i/=j)board%obj(j)=board%obj(i)
    enddo
    board%n=j;marks=.false.
    call commit_edit(.true.)
  end subroutine
  subroutine copy_marks
    integer i
    if(.not.any(marks)) return
    clipboard=layout()
    if(.not.reserve_parts(clipboard,count(marks(:board%n))))then
       call tell('LOW MEMORY / COPY CANCELLED');return
    endif
    do i=1,board%n
       if(marks(i)) call add_part(clipboard,board%obj(i))
    enddo
    call tell('COPIED '//num(clipboard%n)//' PARTS / POINT AND PASTE')
  end subroutine
  subroutine paste_at(x,y)
    integer x,y,i,u,v,j
    type(cell_map) occupied
    type(component) p
    if(clipboard%n==0) return
    call edit_begin
    u=minval(clipboard%obj(:clipboard%n)%x)
    v=minval(clipboard%obj(:clipboard%n)%y)
    marks=.false.
    if(board%serial+clipboard%n>99999999)goto 80
    if(.not.reserve_parts(board,board%n+clipboard%n))goto 80
    if(.not.part_index(board,occupied,clipboard%n))goto 80
    do i=1,clipboard%n
       p=clipboard%obj(i); p%x=p%x+x-u; p%y=p%y+y-v
       if(.not.fits(p,board%width,board%wiring%wide)) goto 80
       if(query(occupied,p%x,p%y)/=0)goto 80
       call add_part(board,p);marks(board%n)=.true.
       do j=0,p%w-1
          call assign_cell(occupied,p%x+merge(0,j,p%k==laser),p%y+merge(j,0,p%k==laser),board%n)
       enddo
    enddo
    if(.not.safe_layout(board)) goto 80
    tool=select_tool; call commit_edit(.true.); return
80  call restore(before)
    call tell('PASTE NEEDS FREE SPACE AND AVAILABLE PARTS')
  end subroutine
  subroutine duplicate
    integer u,v,w
    if(.not.any(marks)) return
    call copy_marks
    if(clipboard%n==0)return
    associate(p=>clipboard%obj(:clipboard%n))
      u=minval(p%x); v=minval(p%y); w=maxval(p%x+p%w)-u
    end associate
    toast_ticks=0; toast=''
    call paste_at(u+w,v)
    if(index(toast,'PASTE NEEDS')==1) call paste_at(u,v-1)
  end subroutine
  subroutine shift_marks(dx,dy)
    integer dx,dy,i,j
    type(cell_map) occupied
    call restore(before)
    if(.not.part_index(before%b,occupied,0))goto 80
    bad_drop=.false.
    do i=1,board%n
       if(.not.marks(i)) cycle
       associate(p=>board%obj(i))
         p%x=p%x+dx; p%y=p%y+dy
         if(.not.fits(p,board%width,board%wiring%wide)) goto 80
         j=query(occupied,p%x,p%y)
         if(j>0) then
            if(.not.marks(j)) goto 80
         endif
       end associate
    enddo
    return
80  bad_drop=.true.; call restore(before)
  end subroutine
  subroutine nudge(dx,dy)
    integer dx,dy
    call edit_begin
    call shift_marks(dx,dy)
    if(.not.bad_drop) call commit_edit(.true.)
    bad_drop=.false.
  end subroutine
  function brush(k,x,y) result(p)
    integer k,x,y
    type(component) p
    p=component(0,k,x,y)
    if(board%wiring%wide)then
       if(k==car)then
          p%w=3;p%travel=4
       endif
       if(k==laser)p%w=4
       return
    endif
    if(k==car) then
       p%w=min(3,board%width-x); p%travel=4
       if(x+p%w+4>board%width) p%d=3
    else if(k==laser) then
       p%w=min(4,16-y)
    endif
  end function
  logical function placeable(p)
    type(component) p
    integer i
    placeable=.false.
    if(.not.fits(p,board%width,board%wiring%wide)) return
    if(board%n>=part_limit.or.board%serial>=99999999) return
    if(quota(p%k)>1.and.quota(p%k)<max_parts)then
       if(count(board%obj(:board%n)%k==p%k)>=quota(p%k))return
    endif
    if(preview_valid.and.drag==0.and.p%w==1)then
       i=query(parts_at,p%x,p%y)
       if(i==0)then
          placeable=.true.;return
       endif
    endif
    do i=1,board%n
       associate(q=>board%obj(i))
         if((q%k>car.and.q%k/=flag_part).or.(p%k>car.and.p%k/=flag_part)) cycle
         if(p%k<=5.and.q%k<=5) cycle
         if(q%k==p%k.and.quota(p%k)==1) cycle
         if(p%x+merge(1,p%w,p%k==laser)<=q%x.or.q%x+merge(1,q%w,q%k==laser)<=p%x) cycle
         if(p%y+merge(p%w,1,p%k==laser)<=q%y.or.q%y+merge(q%w,1,q%k==laser)<=p%y) cycle
         return
       end associate
    enddo
    placeable=.true.
  end function
  subroutine dab(x,y,k)
    integer x,y,k,i
    type(component) p
    if(.not.within(x,y))return
    if(.not.board%wiring%wide.and.(x<0.or.x>=board%width.or.y<2.or.y>15))return
    i=locate(board,x,y)
    if(k==eraser) then
       if(i>0) then
          call strip(board,i); marks=.false.; editor_sound=2
       endif
       return
    endif
    if(k<1.or.(k>16.and.k/=flag_part)) return
    p=brush(k,x,y)
    if(.not.placeable(p)) then
       call tell('NO ROOM OR PART LIMIT / SELECT A PART TO MOVE IT'); return
    endif
    if(quota(k)==1) then
       i=findloc(board%obj(:board%n)%k,k,dim=1)
       if(i/=0) then
          board%obj(i)%x=x; board%obj(i)%y=y
          marks=.false.; marks(i)=.true.; return
       endif
    endif
    if(i>0) then
       if(board%obj(i)%k==k) return
       if(board%obj(i)%k<=5.and.k<=5) call strip(board,i)
    endif
    if(.not.reserve_parts(board,board%n+1))then
       call tell('TILE BUDGET FULL / SAVE A COPY');return
    endif
    call add_part(board,p)
    marks=.false.; marks(board%n)=.true.; editor_sound=9
  end subroutine
  subroutine stroke_start(button,shift,multi)
    integer button,i,k,j,xx
    type(cell_map) row_index
    logical shift,multi
    if(drag/=0) return
    ax=gx; ay=gy; lastx=ax; lasty=ay
    call edit_begin
    i=locate(board,gx,gy)
    k=tool
    if(button==3) k=eraser
    if(button==2) then
       drag=5; pan_from=panx; pan_top=pany; ax=mx; ay=my; return
    endif
    if(k==picker) then
       if(i>0) tool=board%obj(i)%k
    else if(k==select_tool.or.shift) then
       if(i==0) then
          if(.not.shift) marks=.false.
          drag=3
       else
          if(.not.shift.and..not.marks(i)) marks=.false.
          marks(i)=.not.shift.or..not.marks(i)
          if(multi.and.board%obj(i)%k<=5) then
             if(.not.part_index(board,row_index,0))return
             do k=-1,1,2
                xx=gx+k
                do
                   j=query(row_index,xx,gy)
                   if(j==0) exit
                   if(board%obj(j)%k/=board%obj(i)%k) exit
                   marks(j)=.true.; xx=xx+k
                enddo
             enddo
          endif
          drag=4
       endif
       before%marks=marks(:board%n)
    else
       drag=merge(2,1,k==eraser)
       call dab(ax,ay,k)
    endif
  end subroutine
  subroutine stroke_move
    integer i,n
    if(drag==5) then
       panx=pan_from+(ax-mx)/zoom; pany=pan_top+(ay-my)/zoom
       call clamp_camera
       return
    endif
    if(gx==lastx.and.gy==lasty) return
    select case(drag)
    case(1,2)
       if(drag==1.and.tool>5.and.tool<=14) return
       n=max(abs(gx-lastx),abs(gy-lasty),1)
       if(n>2048)return
       do i=1,n
          call dab(lastx+(gx-lastx)*i/n,lasty+(gy-lasty)*i/n,merge(eraser,tool,drag==2))
       enddo
    case(3)
       marks(:board%n)=before%marks
       do i=1,board%n
          associate(p=>board%obj(i))
            if(p%x<=max(ax,gx).and.p%x+merge(1,p%w,p%k==laser)>min(ax,gx).and.&
               p%y<=max(ay,gy).and.p%y+merge(p%w,1,p%k==laser)>min(ay,gy)) marks(i)=.true.
          end associate
       enddo
    case(4)
       call shift_marks(gx-ax,gy-ay)
    end select
    lastx=gx; lasty=gy
  end subroutine
  subroutine stroke_end
    logical modified
    if(drag==0) return
    modified=before%b%n/=board%n.or.before%b%serial/=board%serial
    if(.not.modified) modified=any(before%b%obj(:board%n)%x/=board%obj(:board%n)%x).or.&
         any(before%b%obj(:board%n)%y/=board%obj(:board%n)%y)
    if(modified.and.drag/=5) call commit_edit(.true.)
    drag=0; bad_drop=.false.
  end subroutine
  subroutine adjust(field,step)
    integer field,step,i
    call edit_begin
    i=findloc(marks,.true.,dim=1)
    select case(field)
    case(5)
       board%style=modulo(board%style-1+step,4)+1
    case(6)
       board%width=max(32,min(64,board%width+step*4))
    case default
       if(i==0) return
       associate(p=>board%obj(i))
         select case(field)
         case(1)
            if(p%k<=5) then
               call resize_row(i,step)
            else if(p%k==laser.or.p%k==car) then
               p%w=p%w+step
            endif
         case(2)
            p%d=modulo(p%d-1+step,4)+1
         case(3)
            p%travel=p%travel+step
         case(4)
            p%duration=p%duration+step*5
         case(7)
            if(p%k<=5) p%k=modulo(p%k-1+step,5)+1
         end select
       end associate
    end select
    call commit_edit(field/=5)
    call clamp_camera
  end subroutine
  subroutine resize_row(i,step)
    integer i,step,j,x,y,k,last
    type(cell_map) row_index
    if(.not.part_index(board,row_index,0))return
    x=board%obj(i)%x; y=board%obj(i)%y; k=board%obj(i)%k
    last=i
    do
       j=query(row_index,x+1,y)
       if(j==0) exit
       if(board%obj(j)%k/=k) exit
       x=x+1; last=j
    enddo
    if(step>0) then
       if(j==0.and.(board%wiring%wide.or.x+1<board%width)) call add_part(board,component(0,k,x+1,y))
    else
       call strip(board,last); marks=.false.
       if(i/=last) marks(merge(i,i-1,i<last))=.true.
    endif
  end subroutine
end module
