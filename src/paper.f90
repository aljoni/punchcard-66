! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! Paper is passive. No character set, operation code or magic pattern
! lives on the stock. Each pair of 12-bit columns occupies three bytes.
module paper_stock
  implicit none
  integer,parameter :: g_reader=45,g_punch=46,g_tread=47,g_tpunch=48,g_bin=49,g_press=50,g_stock=51,g_coil=52
  integer,parameter :: card_form=1,reels=2,loops=3,card_len=160,max_roll=1048575,stock_budget=12000000
  integer,parameter :: max_pile=32768,max_pockets=32768
  integer,parameter :: op_hole=1,op_take=2,op_split=3,op_join=4,op_reverse=5,op_shift=6,op_loop=7,op_discard=8,&
       op_title=9,op_note=10,op_name=11,op_stock=12,op_remove=13,op_home=14,op_feed=15,op_out=16,op_step=17,op_fire=18
  character(2),parameter :: row_id(12)=[character(2)::'12','11','0','1','2','3','4','5','6','7','8','9']
  type bundle
     integer :: form=0,n=0,first=1
     character(24) :: title=''
     character(:),allocatable :: raw
  end type
  type consignment
     integer :: owner=0,lane=0
     type(bundle) :: parcel
  end type
  type handling
     integer :: op=0,a=0,b=0,row=0,col=0,value=0
     character(24) :: text=''
  end type
  type inventory
     type(bundle),allocatable :: bin(:)
     integer :: base=0,used=0
  end type
  ! Undo log. Stepping and clock edges use the ordinary packed board tape.
  ! Transfers reverse one dequeue. Only a physical edit of a *whole*
  ! stack (cut, collate etc.) needs the previous contents of that stack.
  type alteration
     integer :: src=0,dst=0,seq=0,pos=0,was=0
     type(bundle),allocatable :: prior
  end type
  type ledger
     integer :: n=0,cost=0
     type(alteration),allocatable :: change(:)
  end type
  type paper_tape
     type(ledger) :: log(900)
     integer :: slot=0,bytes=0
  end type
  type(inventory),save,target :: game_freight
  type(paper_tape),save,target :: game_log
  type(inventory),pointer,save :: freight=>game_freight
  type(paper_tape),pointer,save :: journal=>game_log
  integer,parameter :: journal_limit=33554432
  character(60) :: paper_message=''
  integer :: clack=0
contains
  integer function channels(k)
    integer k
    channels=merge(8,12,k==g_tread.or.k==g_tpunch.or.k==g_coil)
  end function
  integer function weight_of(b)
    type(bundle),intent(in) :: b
    weight_of=merge(card_len,1,b%form==card_form)*b%n
  end function
  integer function columns_of(b)
    type(bundle),intent(in) :: b
    columns_of=merge(80,b%n,b%form==card_form)
  end function
  integer function base_byte(b,j)
    type(bundle),intent(in) :: b
    integer j
    base_byte=mod(b%first+j-2,len(b%raw)/card_len)*card_len
  end function
  function piece(b,j) result(s)
    type(bundle),intent(in) :: b
    integer j,i
    character(card_len) s
    i=base_byte(b,j);s=b%raw(i+1:i+card_len)
  end function
  function serial_stock(b) result(data)
    type(bundle),intent(in) :: b
    character(:),allocatable :: data
    integer i
    allocate(character(weight_of(b))::data)
    if(b%n==0)return
    if(b%form/=card_form)then
       data=b%raw
    else
       do i=1,b%n
          data((i-1)*card_len+1:i*card_len)=piece(b,i)
       enddo
    endif
  end function
  function blank_pack(form,n) result(b)
    integer form,n
    type(bundle) b
    b%form=form;b%n=n
    if(form==card_form)then
       b%title='CARD STOCK'
       b%raw=repeat(repeat(achar(0),120)//repeat(' ',40),n)
    else
       b%title='PAPER REEL'
       b%raw=repeat(achar(0),n)
    endif
  end function
  integer function holes(b,j,col) result(v)
    type(bundle),intent(in) :: b
    integer j,col,i
    v=0
    if(b%n==0.or.col<1.or.col>columns_of(b).or.j<1.or.j>b%n)return
    if(b%form/=card_form)then
       v=ichar(b%raw(col:col));return
    endif
    i=base_byte(b,j)
    v=ichar(b%raw(i+col:i+col))
    i=i+81+(col-1)/2
    v=v+256*ibits(ichar(b%raw(i:i)),mod(col-1,2)*4,4)
  end function
  ! Only the creative desk and time reversal may replace existing holes.
  subroutine imprint(b,j,col,v)
    type(bundle) b
    integer j,col,v,i,h
    if(b%form/=card_form)then
       b%raw(col:col)=achar(iand(v,255));return
    endif
    i=base_byte(b,j);b%raw(i+col:i+col)=achar(iand(v,255))
    i=i+81+(col-1)/2;h=ichar(b%raw(i:i))
    call mvbits(v,8,4,h,mod(col-1,2)*4)
    b%raw(i:i)=achar(h)
  end subroutine
  ! Ring buffers grow geometrically. Removing or adding one card at
  ! either end does not shift the remaining card_form.
  logical function card_space(b,n)
    type(bundle) b
    integer n,m,j,stat
    character(:),allocatable :: tmp
    card_space=.false.
    if(n>max_pile)return
    m=0
    if(allocated(b%raw))m=len(b%raw)/card_len
    if(m<n)then
       allocate(character(card_len*max(2*m,n))::tmp,stat=stat)
       if(stat/=0)return
       do j=1,b%n
          tmp((j-1)*card_len+1:j*card_len)=piece(b,j)
       enddo
       b%first=1;call move_alloc(tmp,b%raw)
    endif
    card_space=.true.
  end function
  subroutine swap_bins(a,b)
    type(bundle) a,b,temp
    call move_alloc(a%raw,temp%raw)
    temp%title=a%title;temp%first=a%first;temp%n=a%n;temp%form=a%form
    call move_alloc(b%raw,a%raw)
    a%title=b%title;a%first=b%first;a%n=b%n;a%form=b%form
    call move_alloc(temp%raw,b%raw)
    b%title=temp%title;b%first=temp%first;b%n=temp%n;b%form=temp%form
  end subroutine
  logical function shift_one(a,b,inverse)
    type(bundle) a,b
    logical inverse
    integer i,j
    shift_one=.false.
    if(a%n==0)return
    if(a%form/=card_form)then
       if(b%n/=0)return
       call swap_bins(a,b)
    else
       if(b%n>0.and.b%form/=card_form)return
       if(.not.card_space(b,b%n+1))return
       b%form=card_form
       if(inverse)then
          b%first=modulo(b%first-2,len(b%raw)/card_len)+1
          i=base_byte(b,1);j=a%n
       else
          i=base_byte(b,b%n+1);j=1
       endif
       b%raw(i+1:i+card_len)=piece(a,j)
       if(.not.inverse)a%first=mod(a%first,len(a%raw)/card_len)+1
       a%n=a%n-1;b%n=b%n+1
    endif
    shift_one=.true.
  end function
  subroutine forget_paper
    integer i
    do i=1,900
       if(allocated(journal%log(i)%change))deallocate(journal%log(i)%change)
       journal%log(i)%n=0;journal%log(i)%cost=0
    enddo
    journal%slot=0;journal%bytes=0
  end subroutine
  subroutine paper_frame(i)
    integer i
    journal%slot=i
    associate(l=>journal%log(i))
      journal%bytes=journal%bytes-l%cost
      if(allocated(l%change))deallocate(l%change)
      l%n=0;l%cost=0
    end associate
  end subroutine
  logical function note_change(a,b,j,c,v,whole)
    integer a,b,j,c,v,stat,n,amount
    logical whole
    type(alteration),allocatable :: more(:)
    note_change=.true.
    if(journal%slot==0)return
    note_change=.false.
    amount=48
    if(whole)then
       amount=amount+96
       if(allocated(freight%bin(a)%raw))amount=amount+len(freight%bin(a)%raw)
    endif
    if(journal%bytes+amount>journal_limit)then
       paper_message='PAPER HISTORY FULL / ADVANCE TIME OR REWIND';return
    endif
    associate(l=>journal%log(journal%slot))
      n=l%n
      if(.not.allocated(l%change))then
         allocate(l%change(1),stat=stat)
         if(stat/=0)return
      else if(n>=size(l%change))then
         allocate(more(2*n),stat=stat)
         if(stat/=0)return
         more(:n)=l%change;call move_alloc(more,l%change)
      endif
      associate(d=>l%change(n+1))
        d%src=a;d%dst=b;d%seq=j;d%pos=c;d%was=v
        if(whole)then
           allocate(d%prior,stat=stat)
           if(stat/=0)return
           d%prior=freight%bin(a)
        endif
      end associate
      l%n=n+1;l%cost=l%cost+amount;journal%bytes=journal%bytes+amount
    end associate
    note_change=.true.
  end function
  subroutine undo_paper(slot)
    integer slot,i,a,b
    logical ok
    associate(l=>journal%log(slot))
      do i=l%n,1,-1
         associate(d=>l%change(i))
           a=d%src;b=d%dst
           if(allocated(d%prior))then
              freight%used=freight%used+weight_of(d%prior)-weight_of(freight%bin(a))
              call swap_bins(freight%bin(a),d%prior)
           else if(d%seq==-1)then
              call swap_bins(freight%bin(a),freight%bin(b))
           else if(b/=0)then
              ok=shift_one(freight%bin(b),freight%bin(a),.true.)
              if(.not.ok)error stop 'paper journal invariant'
              freight%bin(b)%form=d%was
           else
              call imprint(freight%bin(a),d%seq,d%pos,d%was)
           endif
         end associate
      enddo
    end associate
    call paper_frame(slot)
    journal%slot=0
  end subroutine
  logical function transfer_one(a,b)
    integer a,b
    transfer_one=.false.
    associate(x=>freight%bin(a),y=>freight%bin(b))
      if(x%n==0.or.a==b)return
      if(x%form==card_form)then
         if(y%n>0.and.y%form/=card_form)return
         if(.not.card_space(y,y%n+1))return
      else if(y%n/=0)then
         return
      endif
      if(.not.note_change(a,b,0,0,y%form,.false.))return
      transfer_one=shift_one(x,y,.false.)
    end associate
  end function
  logical function perforate(a,j,c,v,erase)
    integer a,j,c,v,t
    logical erase
    perforate=.false.
    associate(x=>freight%bin(a))
      if(j<1.or.j>x%n.or.c<1.or.c>columns_of(x))return
      t=holes(x,j,c)
      if(merge(iand(t,not(v)),ior(t,v),erase)==t)then
         perforate=.true.;return
      endif
      if(.not.note_change(a,0,j,c,t,.false.))return
      call imprint(x,j,c,merge(iand(t,not(v)),ior(t,v),erase))
      perforate=.true.
    end associate
  end function


  logical function make_pocket(last)
    integer last,i,stat
    type(bundle),allocatable :: larger(:)
    make_pocket=.false.
    if(.not.allocated(freight%bin))return
    if(last<1.or.last>freight%base+max_pockets)return
    if(last>size(freight%bin))then
       allocate(larger(min(freight%base+max_pockets,max(last,2*size(freight%bin)-freight%base))),stat=stat)
       if(stat/=0)return
       do i=1,size(freight%bin)
          call swap_bins(freight%bin(i),larger(i))
       enddo
       call move_alloc(larger,freight%bin)
    endif
    make_pocket=.true.
  end function
  logical function stock_edit(e,creative) result(ok)
    type(handling) e
    logical creative
    integer a,b,j,c,v,t,u,n,f,k,price
    type(bundle) x,y
    character(:),allocatable :: s,r
    character(card_len) single
    ok=.false.;a=e%a;b=e%b;j=e%row;c=e%col;v=e%value
    if(.not.make_pocket(a))return
    if(.not.make_pocket(b))return
    if(min(j,c,v)<0.or.max(j,c,v)>max_roll)return
    associate(left=>freight%bin(a),right=>freight%bin(b))
      n=left%n;f=left%form
      if(e%op/=op_stock.and.n==0)return
      if(e%op==op_hole.or.e%op==op_remove)then
         if(e%op==op_remove.and..not.creative)return
         if(v>=merge(4096,256,f==card_form).or.v==0)return
         ok=perforate(a,j,c,v,e%op==op_remove);return
      endif
      if(e%op==op_take)then
         if(a==b.or.right%n/=0)return
         if(.not.note_change(a,b,-1,0,0,.false.))return
         call swap_bins(left,right);ok=.true.;return
      endif
      if(e%op==op_stock)then
         if(n/=0.or.c<1.or.v<1.or.v>3)return
         if(v==card_form.and.c>max_pile)return
         if(freight%used+merge(card_len,1,v==card_form)*c>stock_budget)return
         x=blank_pack(v,c)
      else
         x%title=left%title;x%form=f;x%n=n;x%raw=serial_stock(left)
      endif
      select case(e%op)
      case(op_stock)
      case(op_discard)
         x=bundle()
      case(op_loop)
         if(f==card_form)return
         x%form=5-f
      case(op_title)
         x%title=e%text
      case(op_name,op_note)
         if(f/=card_form.or.j<1.or.j>n)return
         k=(j-1)*card_len+120
         if(e%op==op_name)x%raw(k+1:k+16)=e%text(:16)
         if(e%op==op_note)x%raw(k+17:k+40)=e%text
      case(op_shift)
         if(f/=card_form.or.min(j,c)<1.or.max(j,c)>n)return
         single=piece(x,j)
         t=(j-1)*card_len;u=(c-1)*card_len
         s=x%raw(:t)//x%raw(t+card_len+1:)
         x%raw=s(:u)//single//s(u+1:)
      case(op_reverse)
         if(f/=card_form)return
         do k=1,n
            x%raw((k-1)*card_len+1:k*card_len)=piece(left,n+1-k)
         enddo
      case(op_split,op_join)
         if(a==b.or.f==loops)return
         y%title=right%title;y%form=right%form;y%n=right%n;y%raw=serial_stock(right)
         t=merge(card_len,1,f==card_form)
         if(e%op==op_split)then
            if(c<1.or.c>n.or.y%n>0)return
            y%form=f;y%title=x%title
            if(v==1.and.f==card_form)then
               y%raw=piece(x,c);y%n=1
               x%raw=x%raw(:(c-1)*t)//x%raw(c*t+1:);x%n=n-1
            else
               if(c==n)return
               y%raw=x%raw(c*t+1:);x%raw=x%raw(:c*t)
               x%n=c;y%n=n-c
            endif
         else
            if(y%n==0.or.y%form/=f.or.c>n.or.n+y%n>merge(max_pile,max_roll,f==card_form))return
            x%raw=x%raw(:c*t)//y%raw//x%raw(c*t+1:)
            x%n=n+y%n;y=bundle()
         endif
         if(.not.note_change(b,0,0,0,0,.true.))return
      case default
         return
      end select
      if(.not.note_change(a,0,0,0,0,.true.))return
      if(e%op==op_split.or.e%op==op_join)then
         freight%used=freight%used+weight_of(y)-weight_of(right)
         call swap_bins(y,right)
      endif
      freight%used=freight%used+weight_of(x)-weight_of(left)
      call swap_bins(x,left)
      ok=.true.
    end associate
  end function
end module
