! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! No access to the campaign pilot, recorded tapes, score files or editor.
! Each child of the queue is obtained solely by clocking the real CPU.
module search
  use address_space, only: has_prize,rails,wide_world
  use layouts, only: memory_error,layout,install_layout,fault,max_ticks,rack,bits,restore_board,&
       g_key,g_button,within_reach,wiring_map
  implicit none
  include 'machine.inc'
  private
  integer,parameter,public :: idle=0,busy=1,solved=2,limited=3,cancelled=4,invalid=5
  integer,parameter,public :: any_exit=1,all_tubes=2,faster=3
  integer,public :: search_status=idle,examined=0,expanded=0,peak_nodes=0,best_tasks=0,total_tasks=0
  integer,public :: budget_bytes=0,mode=1,limit_kind=2,bound=0,search_ms=0
  character(32),public :: objective=''
  character(:),allocatable,public :: candidate
  public :: begin_search,search_slice,stop_search
  type branch
     integer :: cpu(nreg),parent,buttons,span,cost
  end type
  type(branch),allocatable :: nodes(:)
  integer,allocatable :: heap(:),seen(:),visits(:),owner(:)
  integer(8),allocatable :: states(:,:)
  integer :: words,used,queued,limit,step_size,stamp_best,visit_mask
  integer(8) :: began,rate
  logical :: need_tube
contains
  subroutine stop_search
    if(search_status==busy) search_status=cancelled
    if(allocated(nodes)) deallocate(nodes,heap,seen,visits,states,owner)
  end subroutine
  subroutine begin_search(b,goal,budget,baseline)
    type(layout) b
    integer goal,budget,baseline
    integer,parameter :: max_nodes(3)=[20000,120000,420000]
    integer i,stat
    call stop_search
    if(allocated(candidate)) deallocate(candidate)
    search_status=invalid; examined=0; expanded=0; peak_nodes=0; search_ms=0
    best_tasks=0; stamp_best=huge(1); total_tasks=0; budget_bytes=0; objective='CHECK THE LAYOUT'
    if(b%wiring%bench.or.fault(b)/='') return
    if(goal<1.or.goal>3.or.budget<1.or.budget>3) return
    call install_layout(b)
    need_tube=goal==all_tubes.and.has_prize
    total_tasks=2+nb+nr+merge(1,0,need_tube)
    mode=goal; limit_kind=budget; bound=max_ticks+1
    if(goal==faster.and.baseline>0) bound=baseline
    limit=max_nodes(budget); step_size=8
    words=rack%n+merge(3,0,wide_world)
    if(words>0)limit=min(limit,80000000/(172+8*words))
    if(allocated(wiring_map%stations))then
       search_status=limited;objective='PAPER / USE PLAYTEST';return
    endif
    if(rack%n>8192.or.memory_error)then
       search_status=limited;objective='LARGE RACK / USE PLAYTEST';return
    endif
    i=1
    do while(i<2*limit)
       i=i*2
    enddo
    visit_mask=min(262144,i)-1
    allocate(nodes(limit),heap(limit),seen(0:i-1),visits(0:visit_mask),states(words,limit),owner(0:i-1),stat=stat)
    if(stat/=0) then
       if(allocated(nodes)) deallocate(nodes)
       if(allocated(states)) deallocate(states)
       if(allocated(owner)) deallocate(owner)
       if(allocated(heap)) deallocate(heap)
       if(allocated(seen)) deallocate(seen)
       if(allocated(visits)) deallocate(visits)
       search_status=limited; objective='INSUFFICIENT MEMORY'; return
    endif
    budget_bytes=limit*storage_size(nodes(1))/8+4*(limit+2*i+visit_mask+1)+8*words*limit
    seen=0; visits=0; used=0; queued=0
    search_status=busy
    call system_clock(began,rate)
    call enqueue(0,1,0)
  end subroutine
  integer function fold(h,x)
    integer h,x
    fold=ieor(ishftc(h,7),x)
    fold=ieor(fold,ishft(fold,-15))
    fold=ieor(fold,ishft(fold,11))
  end function
  integer function fingerprint(coarse)
    logical coarse
    integer h,i
    h=phase+4*tube+8*lit(1)+16*lit(2)+32*plug(1)+128*plug(2)
    if(coarse) then
       h=fold(h,px/192+128*(py/192))
       if(ground/=0) h=fold(h,ground+4)
    else
       if(wide_world)then
          h=fold(fold(h,px/72),py/64)
          h=fold(h,falling(0)/256)
       else
          h=fold(h,px/72+256*(py/64))
       endif
       h=fold(h,((vx+40)/12)+8*((vy+88)/12)+160*jhold+320*(ground+2))
       h=fold(h,min(1,hang)+2*min(1,buffer))
       do i=1,nb
          if(wide_world)then
             h=fold(fold(fold(h,bx(i)/96),by(i)/96),bv(i)/24)
          else
             h=fold(h,bx(i)/96+256*(by(i)/96)+16384*(bv(i)/24))
          endif
       enddo
       if(nl>0) h=fold(h,ticks/24)
       do i=1,rack%n
          h=fold(h,int(ibits(bits(i),0,30)))
          h=fold(h,int(ibits(bits(i),30,30)))
       enddo
    endif
    h=ieor(h,ishft(h,-16))
    fingerprint=merge(h,1,h/=0)
  end function
  integer function priority()
    integer k,d,goal_distance,distance,i,j,progress,penalty,cost,push,direction
    character(32) next
    progress=count(plug/=0)+sum(lit)+min(phase,1)
    if(need_tube) progress=progress+tube
    goal_distance=1000000000; next='REACH OUT'; penalty=0
    if(phase==0) call consider(cx,cy+128,'COLLECT THE CARD')
    if(need_tube.and.tube==0) call consider(tx,ty+128,'RECOVER THE TUBE')
    do i=1,nr
       if(lit(i)==0) call consider(rx(i),ry(i),'TOUCH A RELAY')
    enddo
    do i=1,nb
       if(plug(i)/=0) cycle
       d=1000000000; direction=1
       do j=1,nb
          if(any(plug==j)) cycle
          distance=int(min(999999999_8,abs(bx(i)-padx(j))+2_8*abs(by(i)-pady(j))))
          if(distance<d) then
             direction=sign(1,padx(j)-bx(i)); d=distance
          endif
       enddo
       penalty=penalty+d/12
       call consider(bx(i)-direction*(bw+hw),by(i),'PARK A MAGNETIC CORE')
    enddo
    if(goal_distance==1000000000) call consider(ex,ey,'REACH OUT')
    k=iand(fingerprint(.true.),visit_mask)
    visits(k)=visits(k)+1
    cost=goal_distance/8+penalty
    if(progress>best_tasks.or.(progress==best_tasks.and.cost<stamp_best)) then
       best_tasks=progress; stamp_best=cost; objective=next
    endif
    ! Reward discovery of new positions and objective combinations. Keep
    ! alternatives in the queue when the nearest target is behind a wall.
    priority=cost-1600*progress+ticks*merge(3,1,mode==faster)+min(500,visits(k))*18
    if(ground/=0) priority=priority-38
  contains
    subroutine consider(x,y,name)
      integer x,y
      character(*) name
      integer v
      v=int(min(999999999_8,abs(px-x)+2_8*abs(py-y)))
      if(v<goal_distance) then
         goal_distance=v; next=name
      endif
    end subroutine
  end function
  subroutine enqueue(parent,mask,n)
    integer parent,mask,n,h,i,j,k
    h=fingerprint(.false.)
    i=iand(h,size(seen)-1)
    do while(seen(i)/=0)
       if(seen(i)==h) then
          if(rack%n==0) return
          if(all(states(:rack%n,owner(i))==bits(:rack%n))) return
       endif
       i=iand(i+1,size(seen)-1)
    enddo
    seen(i)=h
    used=used+1; peak_nodes=used
    owner(i)=used
    if(rack%n>0) states(:rack%n,used)=bits(:rack%n)
    if(wide_world)states(rack%n+1:,used)=falling
    nodes(used)=branch(regs,parent,mask,n,priority())
    queued=queued+1; j=queued
    do while(j>1)
       k=j/2
       if(nodes(heap(k))%cost<=nodes(used)%cost) exit
       heap(j)=heap(k); j=k
    enddo
    heap(j)=used
  end subroutine
  integer function pop()
    integer i,j,k
    pop=heap(1)
    i=heap(queued); queued=queued-1; j=1
    do while(2*j<=queued)
       k=2*j
       if(k<queued) then
          if(nodes(heap(k+1))%cost<nodes(heap(k))%cost) k=k+1
       endif
       if(nodes(i)%cost<=nodes(heap(k))%cost) exit
       heap(j)=heap(k); j=k
    enddo
    heap(j)=i
  end function
  subroutine reconstruct(parent,mask,n)
    integer parent,mask,n,j,m,t,u
    character(*),parameter :: buttons='0123456789ABCDEF'
    j=parent; m=mask; t=ticks; u=n
    allocate(character(t)::candidate)
    do while(t>0)
       candidate(t-u+1:t)=repeat(buttons(mod(m,8)+1:mod(m,8)+1),u)
       candidate(t-u+1:t-u+1)=buttons(m+1:m+1)
       t=t-u
       m=nodes(j)%buttons; u=nodes(j)%span; j=nodes(j)%parent
    enddo
    search_status=solved; best_tasks=total_tasks; objective='OUT REACHED'
  end subroutine
  subroutine search_slice(amount)
    integer amount,i,j,m,d,t,n,u,idx,count_masks
    integer,parameter :: moves(12)=[2,0,1,6,4,5,10,8,9,14,12,13]
    integer(8) now,start_time
    if(search_status/=busy) return
    call system_clock(start_time)
    do i=1,amount
       if(used>=limit.or.queued==0) then
          search_status=limited; exit
       endif
       idx=pop(); expanded=expanded+1
       regs=nodes(idx)%cpu
       count_masks=merge(12,6,phase>0.and.(rails.or.any(deck==2.or.deck==3)))
       do u=1,rack%n
          if(any(rack%c(u)%k==[g_key,g_button]).and.within_reach(rack%c(u))) count_masks=12
       enddo
       do j=1,count_masks
          regs=nodes(idx)%cpu; m=moves(j)
          ! A held jump when falling with no grace cannot add thrust.
          if(btest(m,2).and.ground==0.and.hang==0.and.vy>=0) cycle
          if(wide_world)falling=int(states(rack%n+1:,idx))
          if(rack%n>0)call restore_board(states(:rack%n,idx))
          n=step_size
          if(nl>0.and.m==1.and.ground/=0.and.vx==0) n=24
          n=min(n,min(bound-1,4800)-ticks)
          if(n<=0) cycle
          examined=examined+1
          do t=1,n
             call cycle(mod(m,4)-1,ibits(m,2,1),merge(ibits(m,3,1),0,t==1))
             if(dead/=0.or.won/=0) exit
          enddo
          if(won/=0.and.(tube==1.or..not.need_tube)) then
             call reconstruct(idx,m,t)
             exit
          endif
          if(dead==0.and.won==0) call enqueue(idx,m,n)
          if(used>=limit) exit
       enddo
       if(search_status/=busy) exit
       if(mod(i,8)==0.or.rack%n>0) then
          call system_clock(now)
          if(now-start_time>=rate/250) exit
       endif
    enddo
    call system_clock(now)
    search_ms=int((now-began)*1000/rate)
    if(search_status/=busy) call stop_search
  end subroutine
end module
