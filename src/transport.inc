! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
  logical function has_paper(r)
    type(patch),intent(in) :: r
    has_paper=allocated(r%stock)
    if(r%n>0)has_paper=has_paper.or.any(transport(r%c(:r%n)%k))
  end function
  integer function stock_size(r)
    type(patch),intent(in) :: r
    integer i
    stock_size=0
    if(.not.allocated(r%stock))return
    do i=1,size(r%stock)
       stock_size=stock_size+weight_of(r%stock(i)%parcel)+96
    enddo
  end function
  subroutine seed_stock(r,id,lane,b)
    type(patch) r
    integer id,lane,n,j
    type(bundle) b
    type(consignment),allocatable :: next(:)
    if(b%n==0)return
    n=0
    if(allocated(r%stock))n=size(r%stock)
    allocate(next(n+1))
    do j=1,n
       next(j)%owner=r%stock(j)%owner;next(j)%lane=r%stock(j)%lane
       call swap_bins(next(j)%parcel,r%stock(j)%parcel)
    enddo
    next(n+1)=consignment(id,lane,b);call move_alloc(next,r%stock)
  end subroutine
  logical function compatible(k,b,lane)
    integer k,lane
    type(bundle) b
    compatible=.false.
    if(.not.transport(k).or.lane<1.or.lane>3)return
    if(k>=g_bin.and.lane/=1)return
    if(k==g_bin.or.k==g_press)then
       compatible=.true.;return
    endif
    if((channels(k)==12).neqv.(b%form==card_form))return
    if(lane==2.and.b%form==card_form.and.b%n>1)return
    compatible=.true.
  end function
  logical function safe_cargo(r,idx)
    type(patch),intent(in) :: r
    integer idx(:),i,j,k,n
    logical,allocatable :: seen(:)
    safe_cargo=.false.
    if(stock_size(r)>stock_budget)return
    allocate(seen(3*r%n+max_pockets));seen=.false.
    do i=1,size(r%stock)
       associate(s=>r%stock(i),b=>r%stock(i)%parcel)
         if(b%form<1.or.b%form>3.or.b%n<1.or.b%n>max_roll.or..not.allocated(b%raw))return
         if(b%form==card_form.and.b%n>max_pile)return
         if(len(b%raw)/=weight_of(b).or.b%first/=1)return
         if(s%owner/=0)then
            j=index_id(r,s%owner,idx)
            if(j==0)return
            if(.not.compatible(r%c(j)%k,b,s%lane))return
            k=3*j-3+s%lane
            if(s%lane==2.and.r%c(j)%initial/4>=columns_of(b))return
         else
            if(s%lane<1.or.s%lane>max_pockets)return
            k=3*r%n+s%lane
         endif
         if(seen(k))return
         seen(k)=.true.
       end associate
    enddo
    safe_cargo=.true.
  end function
  logical function same_cargo(r,s)
    type(patch),intent(in) :: r,s
    integer i,j
    same_cargo=.false.
    if(allocated(r%stock).neqv.allocated(s%stock))return
    if(allocated(r%stock))then
       if(size(r%stock)/=size(s%stock))return
       do i=1,size(r%stock)
          associate(a=>r%stock(i),b=>s%stock(i))
            if(a%owner/=b%owner.or.a%lane/=b%lane)return
            if(a%parcel%form/=b%parcel%form.or.a%parcel%n/=b%parcel%n)return
            if(a%parcel%form==card_form)then
               do j=1,weight_of(a%parcel),card_len
                  if(a%parcel%raw(j:j+119)/=b%parcel%raw(j:j+119))return
               enddo
            else
               if(a%parcel%raw/=b%parcel%raw)return
            endif
          end associate
       enddo
    endif
    same_cargo=.true.
  end function
  subroutine load_stock(r,inv)
    type(patch),intent(in) :: r
    type(inventory),intent(out) :: inv
    integer i,j,m,u,stat
    integer,allocatable :: idx(:)
    logical ok
    if(.not.has_paper(r))return
    inv%base=3*r%n
    m=16
    if(allocated(r%stock))then
       do i=1,size(r%stock)
          if(r%stock(i)%owner==0)m=max(m,r%stock(i)%lane)
       enddo
    endif
    allocate(inv%bin(inv%base+m),stat=stat)
    if(stat/=0)then
       memory_error=.true.;return
    endif
    if(.not.allocated(r%stock))return
    call sorted_ids(r,idx,.false.,ok)
    if(.not.ok)then
       memory_error=.true.;return
    endif
    do i=1,size(r%stock)
       associate(s=>r%stock(i))
         j=index_id(r,s%owner,idx)
         u=merge(3*j-3,inv%base,j>0)+s%lane
         inv%bin(u)=s%parcel
         inv%used=inv%used+weight_of(s%parcel)
       end associate
    enddo
  end subroutine
  subroutine save_stock(r,inv)
    type(patch) r
    type(inventory) inv
    integer i,j,n
    if(allocated(r%stock))deallocate(r%stock)
    if(.not.allocated(inv%bin))return
    n=count(inv%bin%n>0)
    if(n==0)return
    allocate(r%stock(n));n=0
    do i=1,size(inv%bin)
       if(inv%bin(i)%n==0)cycle
       n=n+1
       associate(s=>r%stock(n),b=>inv%bin(i))
         s%lane=i-inv%base
         if(i<=inv%base)then
            j=(i+2)/3;s%owner=r%c(j)%id;s%lane=mod(i-1,3)+1
         endif
         s%parcel%form=b%form;s%parcel%n=b%n;s%parcel%title=b%title
         s%parcel%raw=serial_stock(b)
       end associate
    enddo
  end subroutine
  integer function position_of(word)
    integer(8) word
    position_of=1+int(ibits(word,32,20))
  end function
  subroutine reader_signals(i)
    integer i,n,h,v,pos,k
    k=rack%c(i)%k;h=3*i-1;n=channels(k);pos=position_of(bits(i))
    v=0
    associate(b=>freight%bin(h))
      if(b%n>0)then
         v=ibset(v,n)
         if(k==g_reader.or.k==g_tread)v=ior(v,holes(b,1,pos))
         if(k<=g_tpunch)v=ibset(v,n+1)
         if(pos==columns_of(b))v=ibset(v,n+2)
         if(pos==1)v=ibset(v,n+6)
      endif
    end associate
    if(freight%bin(h-1)%n==0)v=ibset(v,n+3)
    if(k>=g_stock.and.btest(rack%c(i)%initial,1))v=ibclr(v,n+3)
    if(.not.btest(bits(i),29))v=ibset(v,n+4)
    if(btest(bits(i),29))v=ibset(v,n+5)
    if(btest(bits(i),30))v=ibset(v,n+7)
    bits(i)=ior(ibclr_field(bits(i)),int(v,8))
  contains
    integer(8) function ibclr_field(x)
      integer(8) x
      ibclr_field=iand(x,not(1048575_8))
    end function
  end subroutine
  ! LOAD, HOME, EJECT, PUNCH and ADVANCE are edges. Route is a level.
  ! All heads sample old nets. Deliveries wait for the second pass.
  subroutine run_paper
    integer i,h,k,u,edges,rate,phase_now,dest,j,a,op
    logical auto,ok
    if(.not.allocated(freight%bin))return
    do j=1,size(wiring_map%stations)
       i=wiring_map%stations(j);h=i*3-1;k=rack%c(i)%k
       u=sample_pins(i);edges=iand(u,not(int(ibits(bits(i),20,6))))
       bits(i)=ibclr(bits(i),28)
       bits(i)=ibclr(bits(i),27)
       rate=rack%c(i)%arg
       phase_now=int(ibits(bits(i),52,12))+1
       auto=rate>1.and.phase_now>=rate.and.k/=g_coil
       if(phase_now>=rate)phase_now=0
       call mvbits(int(phase_now,8),0,12,bits(i),52)
       call mvbits(int(u,8),0,6,bits(i),20)
       if(iand(edges,47)==0.and..not.auto)cycle
       bits(i)=ibclr(ibclr(bits(i),29),30)
       if(k>=g_bin)then
          if(btest(edges,3).or.btest(edges,0).or.auto)then
             if(freight%bin(h-1)%n>0.or.(k>=g_stock.and.btest(rack%c(i)%initial,1)))then
                bits(i)=ibset(bits(i),28)
             else if(.not.auto)then
                bits(i)=ibset(bits(i),30)
             endif
          endif
          cycle
       endif
       op=0
       if(btest(edges,3))then
          op=op_out
       else if(btest(edges,2))then
          op=op_feed
       else if(btest(edges,1))then
          op=op_home
       else if(iand(edges,33)/=0)then
          if(btest(edges,5))then
             call head_action(i,op_fire,u,ok)
             if(.not.ok)cycle
          endif
          if(btest(edges,0))op=op_step
       else if(auto)then
          if(freight%bin(h)%n==0)then
             if(freight%bin(h-1)%n>0)op=op_feed
          else
             if(k==g_punch.or.k==g_tpunch)then
                call head_action(i,op_fire,u,ok)
                if(.not.ok)cycle
             endif
             op=op_step
             if(freight%bin(h)%form/=loops.and.position_of(bits(i))==columns_of(freight%bin(h)))op=op_out
          endif
       endif
       ! A continuous head exchanges cards on the same edge as column 80.
       ! Each physical move is reversible by the ordinary transfer journal.
       if(btest(edges,0).and.rack%c(i)%duty>1.and.op==op_step)then
          if(freight%bin(h)%n==0)then
             if(freight%bin(h-1)%n>0)call head_action(i,op_feed,u,ok)
             cycle
          else if(position_of(bits(i))==columns_of(freight%bin(h)).and.freight%bin(h)%form/=loops)then
             if(rack%c(i)%duty==3.and.freight%bin(h-1)%n==0)then
                call head_action(i,op_home,u,ok)
             else
                dest=merge(h-1,h+1,rack%c(i)%duty==3)
                ok=transfer_one(h,dest)
                if(ok)then
                   bits(i)=iand(bits(i),not(shiftl(1048575_8,32)))
                   if(freight%bin(h-1)%n>0)call head_action(i,op_feed,u,ok)
                endif
                if(.not.ok)bits(i)=ibset(bits(i),29)
             endif
             cycle
          endif
       endif
       if(op==op_out)then
          bits(i)=ibset(bits(i),28)
       else if(op/=0)then
          call head_action(i,op,u,ok)
       endif
    enddo
    do j=1,size(wiring_map%stations)
       i=wiring_map%stations(j)
       if(btest(bits(i),28))then
          call head_action(i,op_out,sample_pins(i),ok)
          bits(i)=ibclr(bits(i),28)
       endif
       call reader_signals(i)
    enddo
    ! A later sender can change an earlier hopper's empty contact.
    do j=1,size(wiring_map%stations)
       i=wiring_map%stations(j)
       if(freight%bin(3*i-2)%n/=0)bits(i)=ibclr(bits(i),channels(rack%c(i)%k)+3)
    enddo
  end subroutine
  subroutine head_action(i,op,u,ok)
    integer i,op,u,h,pos,k,dest,q,t
    logical ok
    ok=.false.;k=rack%c(i)%k;h=i*3-1;pos=position_of(bits(i))
    select case(op)
    case(op_feed)
       if(k>=g_bin.or.freight%bin(h)%n/=0)goto 90
       ok=transfer_one(h-1,h);pos=1;clack=15
    case(op_out)
       q=merge(2,1,btest(u,4));dest=wiring_map%chute(q,i)
       if(dest==0)then
          if(q==2.or.k>=g_bin)then
             bits(i)=ibset(bits(i),29);goto 90
          endif
          dest=h+1
       endif
       if(k>=g_bin)h=h-1
       if(freight%bin(h)%n==0)then
          if(k<g_stock.or..not.btest(rack%c(i)%initial,1))goto 90
          ! A blank dispensed on request goes into an empty hopper.
          ok=stock_edit(handling(op_stock,dest,dest,1,merge(1,rack%c(i)%arg,k==g_stock),&
               merge(card_form,reels,k==g_stock)),.false.)
       else
          if(compatible(rack%c((dest+2)/3)%k,freight%bin(h),1+mod(dest-1,3)))ok=transfer_one(h,dest)
       endif
       if(.not.ok)bits(i)=ibset(bits(i),29)
       pos=1;clack=merge(19,16,q==2)
    case(op_home)
       if(freight%bin(h)%n==0)goto 90
       pos=1;ok=.true.;clack=18
    case(op_step)
       if(freight%bin(h)%n==0)goto 90
       pos=pos+1
       if(pos>columns_of(freight%bin(h)))then
          if(freight%bin(h)%form/=loops)goto 90
          pos=1
       endif
       ok=.true.;clack=merge(17,16,channels(k)==8)
    case(op_fire)
       if(k/=g_punch.and.k/=g_tpunch.or.freight%bin(h)%n==0)goto 90
       t=ibits(u,6,channels(k))
       ok=perforate(h,1,pos,t,.false.);clack=14
       ! A full journal must never feed an unpunched column past the head.
       if(.not.ok)bits(i)=ibset(bits(i),29)
    end select
    if(ok)then
       ! Retain a concurrent ordinary head even if a musical head ran last.
       if(allocated(wiring_map%music_head))then
          if(.not.wiring_map%music_head(i))wiring_map%other_clack=clack
       endif
       call mvbits(int(pos-1,8),0,20,bits(i),32)
       bits(i)=ibclr(ibclr(bits(i),29),30)
       return
    endif
90  bits(i)=ibset(bits(i),30);clack=20;wiring_map%other_clack=clack
  end subroutine
