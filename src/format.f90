! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
module deck_format
  use recordings
  use pc_files
  implicit none
  integer,parameter :: max_file=32000000
  character,parameter :: lf=achar(10)
contains
  ! Integrity check for transcription damage. Only simulation proves a run.
  integer function checkword(s)
    character(*) s
    integer i
    integer(8) h
    h=66
    do i=1,len(s)
       h=mod(h*257+ichar(s(i:i)),2147483647_8)
    enddo
    checkword=int(h)
  end function
  logical function printable(s)
    character(*) s
    integer i,j,v,n,t
    printable=.false.; i=1
    do while(i<=len(s))
       v=ichar(s(i:i)); i=i+1
       select case(v)
       case(32:126)
          cycle
       case(194:223)
          n=1; v=iand(v,31)
       case(224:239)
          n=2; v=iand(v,15)
       case(240:244)
          n=3; v=iand(v,7)
       case default
          return
       end select
       if(i+n-1>len(s)) return
       do j=1,n
          t=ichar(s(i:i)); i=i+1
          if(t<128.or.t>191) return
          v=v*64+t-128
       enddo
       if(v<160.or.(n==2.and.v<2048).or.(n==3.and.v<65536)) return
       if(v>1114111.or.(v>=55296.and.v<=57343)) return
       if((v>=8232.and.v<=8238).or.(v>=8294.and.v<=8297)) return
    enddo
    printable=.true.
  end function
  function shown(s) result(t)
    ! Keep UTF-8 intact on disk. The limited panel font uses one fallback
    ! glyph per unsupported code point, never per byte.
    character(*) s
    character(len(s)) t
    integer i,n,k
    t=''; n=0
    do i=1,len_trim(s)
       k=ichar(s(i:i))
       if(k>=128.and.k<192) cycle
       n=n+1
       t(n:n)=merge(s(i:i),'?',k<128)
    enddo
  end function
  include 'paper_format.inc'
  logical function vertical_lift(b)
    type(layout),intent(in) :: b
    vertical_lift=.false.
    if(b%n>0)vertical_lift=any(b%obj(:b%n)%k==car.and.mod(b%obj(:b%n)%d,2)==0)
  end function
  logical function swept(r)
    type(input_run),intent(in) :: r
    swept=allocated(r%keys).and..not.r%legacy_lift
  end function
  function packed(v,kind) result(data)
    type(volume),intent(in) :: v
    character(*) kind
    character(:),allocatable :: data,buf
    character(128) line
    integer n,i,j,start_at,id,stat,cap
    logical extended,sparse,full,paper,musical,mixed
    full=.false.
    data=''
    cap=512;paper=.false.;musical=.false.;mixed=.false.
    do i=1,v%n
       associate(b=>v%bays(i)%plan)
         cap=cap+1024+3*max_ticks+56*b%n+76*b%wiring%n+34*b%wiring%m+80*note_count(b)
         if(b%wiring%n>0)mixed=mixed.or.any(b%wiring%c(:b%wiring%n)%k==g_voice.and.&
              b%wiring%c(:b%wiring%n)%initial>patch_mask)
         musical=musical.or.has_sound(b%wiring)
         paper=paper.or.has_paper(b%wiring).or.musical
         ! Old movies retain the original contact rule, even if added
         ! to a format 4 anthology. Live play always uses the new sweep.
         if(vertical_lift(b))then
            associate(p=>v%bays(i))
              if(swept(p%solution).or.swept(p%computer).or.swept(p%personal))paper=.true.
            end associate
         endif
         cap=cap+2*stock_size(b%wiring)+extra_run(v%bays(i)%personal)+extra_run(v%bays(i)%solution)+&
              extra_run(v%bays(i)%computer)
         cap=min(cap,max_file)
       end associate
    enddo
    allocate(character(cap)::buf,stat=stat)
    if(stat/=0) return
    extended=any(v%bays(:v%n)%plan%wiring%n>0).or.any(v%bays(:v%n)%plan%wiring%bench)
    n=0
    sparse=paper.or.any(v%bays(:v%n)%plan%wiring%wide)
    extended=extended.or.sparse
    call put('P66 '//kind//merge(' 6 6',merge(' 5 5',&
        merge(' 4 4',merge(' 3 3',merge(' 2 2',' 1 1',extended),sparse),paper),musical),mixed))
    call put(num(v%n)//' '//num(merge(v%resume,1,kind=='LOCAL'))//' '//num(merge(1,0,v%collection)))
    if(v%collection) call put_caption(v%info)
    do i=1,v%n
       associate(b=>v%bays(i)%plan,p=>v%bays(i))
         call put_caption(b%info)
         start_at=n+1
         if(sparse)then
            write(line,'(7(i0,1x))')merge(1,0,b%wiring%wide),b%wiring%bounds,note_count(b)
            call put(trim(line))
            do j=1,note_count(b)
               associate(m=>b%notes(j))
                 write(line,'(5(i0,1x))')m%x,m%y,m%x2,m%y2,m%id
                 call put(trim(line));call put(trim(m%name))
               end associate
            enddo
         endif
         write(line,'(4(i0,1x))') b%width,b%style,b%serial,b%n
         call put(trim(line))
         do j=1,b%n
            associate(o=>b%obj(j))
              write(line,'(8(i0,1x))') o%serial,o%k,o%x,o%y,o%w,o%d,o%travel,o%duration
              call put(trim(line))
            end associate
         enddo
         if(extended) then
            associate(r=>b%wiring)
              write(line,'(6(i0,1x))') merge(1,0,r%bench),r%serial,r%n,r%m,r%cols,r%rows
              call put(trim(line))
              do j=1,r%n
                 associate(o=>r%c(j))
                   write(line,'(8(i0,1x))') o%id,o%k,o%x,o%y,o%rot,o%arg,o%duty,o%initial
                   call put(trim(line))
                 end associate
              enddo
              do j=1,r%m
                 associate(w=>r%l(j))
                   write(line,'(6(i0,1x))') w%src,w%op,w%dst,w%ip,w%ch,w%bend
                   call put(trim(line))
                 end associate
              enddo
            end associate
         endif
         if(paper)then
            associate(r=>b%wiring)
              if(allocated(r%stock))then
                 call put(num(size(r%stock)))
                 do j=1,size(r%stock)
                    associate(q=>r%stock(j))
                      call put(num(q%owner)//' '//num(q%lane));call put(stock_text(q%parcel))
                    end associate
                 enddo
              else
                 call put('0')
              endif
            end associate
         endif
         id=checkword(buf(start_at:n))
         if(kind=='RUN'.and.allocated(p%personal%keys)) then
            call put_route(p%personal,'PLAYER')
            call put('UNVERIFIED')
         else
            call put_route(p%solution,'CREATOR')
            call put_route(p%computer,'COMPUTER')
         endif
         if(kind=='LOCAL') then
            call put(num(p%best)//' '//num(p%found))
            call put_route(p%personal,'PLAYER')
         endif
       end associate
    enddo
    call put('END '//num(checkword(buf(:n))))
    if(.not.full)data=buf(:n)
  contains
    subroutine put(s)
      character(*) s
      if(full.or.n+len(s)+1>cap)then
         full=.true.;return
      endif
      buf(n+1:n+len(s)+1)=s//lf
      n=n+len(s)+1
    end subroutine
    subroutine put_caption(a)
      type(caption) a
      call put(trim(a%name)); call put(trim(a%author)); call put(trim(a%note))
      call put(trim(a%tags)); call put(num(a%rating))
    end subroutine
    subroutine put_route(r,origin)
      character(*) origin
      type(input_run) r
      integer t
      if(allocated(r%keys)) then
         call put(repeat('V14 ',merge(1,0,paper.and.r%legacy_lift))//&
              merge('REPLAY ','DIRECT ',r%rechecked)//origin//' '//num(id)//' '//r%keys)
         if(paper.and.allocated(r%events))then
            do t=1,size(r%events)
               associate(e=>r%events(t))
                 write(line,'(6(i0,1x))')e%op,e%a,e%b,e%row,e%col,e%value
                 call put(trim(line));call put(trim(e%text))
               end associate
            enddo
         endif
      else
         call put('UNVERIFIED')
      endif
    end subroutine
  end function

  subroutine unpack(data,v,local,err)
    ! Parse bounded records without list-directed I/O, repeat counts or
    ! allocating from file-supplied numbers. Caller commits only on success.
    character(*),intent(in) :: data
    type(volume),intent(out) :: v
    logical local
    character(*) err
    integer pos,a(8),i,j,first,id,last
    logical ok,extended,sparse,paper,musical,mixed
    integer batches,amount
    character(:),allocatable :: s
    character(5) kind
    err='EMPTY OR TOO LARGE / USE A P66 FILE UNDER 32 MB'
    if(len(data)<20.or.len(data)>max_file) return
    ok=.true.; pos=1
    call take(24)
    err='UNKNOWN FILE OR VERSION / NEED FORMAT 1 TO 6'
    if(.not.ok) return
    if(len(s)<4)return
    mixed=s(len(s)-3:)==' 6 6'
    musical=mixed.or.s(len(s)-3:)==' 5 5'
    paper=musical.or.s(len(s)-3:)==' 4 4'
    sparse=paper.or.s(len(s)-3:)==' 3 3'
    extended=sparse.or.s(len(s)-3:)==' 2 2'
    if(.not.extended.and.len(data)>2000000) return
    if(extended) s=s(:len(s)-4)//' 1 1'
    select case(s)
    case('P66 BAY 1 1')
       kind='BAY'
    case('P66 DECK 1 1')
       kind='DECK'
    case('P66 RUN 1 1')
       kind='RUN'
    case('P66 LOCAL 1 1')
       kind='LOCAL'
    case default
       return
    end select
    if(local.neqv.(kind=='LOCAL')) return
    err='CHECK THE DECK SIZE OR RESUME POSITION'
    call numbers(3)
    if(.not.ok.or.a(1)<1.or.a(1)>max_bays.or.a(2)<1.or.a(2)>a(1).or.a(3)>1) return
    v%n=a(1); v%resume=a(2); v%collection=a(3)==1
    if(.not.local.and.(v%resume/=1.or.(v%collection.neqv.(kind=='DECK')))) return
    if(.not.v%collection.and.v%n/=1) return
    err='CHECK THE TITLE, TEXT LENGTH OR DIFFICULTY'
    if(v%collection) call read_caption(v%info)
    if(.not.ok) return
    do i=1,v%n
       associate(b=>v%bays(i)%plan,p=>v%bays(i))
         err='CHECK THE TITLE, TEXT LENGTH OR DIFFICULTY'
         call read_caption(b%info)
         if(.not.ok) return
         first=pos; err='INVALID BAY SIZE, PART OR CONNECTION'
         if(sparse)then
            call numbers(7,2,5)
            if(.not.ok.or.a(1)>1.or.a(7)>4096.or.12*a(7)>len(data)-pos)return
            b%wiring%wide=a(1)==1; b%wiring%bounds=a(2:6)
            if(.not.b%wiring%wide.and.(any(b%wiring%bounds/=[-horizon,-horizon,horizon,horizon,64]).or.a(7)>0))return
            allocate(b%notes(a(7)),stat=j)
            if(j/=0)return
            do j=1,size(b%notes)
               call numbers(5,1,4)
               if(.not.ok)return
               call take(24)
               if(.not.ok.or..not.printable(s))return
               b%notes(j)=landmark(a(1),a(2),a(3),a(4),a(5),s)
            enddo
         endif
         call numbers(4)
         if(.not.ok.or.a(4)>part_limit.or.16*a(4)>len(data)-pos)return
         if(.not.b%wiring%wide.and.a(4)>944)return
         if(.not.reserve_parts(b,a(4)))return
         b%width=a(1); b%style=a(2); b%serial=a(3); b%n=a(4)
         do j=1,b%n
            call numbers(8,3,4)
            if(.not.ok) return
            b%obj(j)=component(a(1),a(2),a(3),a(4),a(5),a(6),a(7),a(8))
         enddo
         if(extended) then
            err='CHECK CIRCUIT TYPES, TERMINALS AND LIMITS'
            call numbers(6)
            if(.not.ok.or.a(1)>1.or.a(3)>chips.or.a(4)>leads) return
            if(.not.b%wiring%wide.and.a(1)==0.and.(a(3)>896.or.a(4)>4096)) return
            if(16*a(3)+12*a(4)>len(data)-pos) return
            associate(r=>b%wiring)
              err='CIRCUIT OVER LOCAL BUDGET / CHECK PC66_LOGIC_K'
              if(.not.reserve(r,a(3),a(4),.true.)) return
              err='CHECK CIRCUIT TYPES, TERMINALS AND LIMITS'
              r%bench=a(1)==1; r%serial=a(2); r%n=a(3); r%m=a(4)
              r%cols=a(5); r%rows=a(6)
              if(r%bench.and.(v%collection.or.kind=='RUN')) return
              do j=1,r%n
                 call numbers(8,3,4)
                 if(.not.ok) return
                 if(.not.mixed.and.a(2)==g_voice.and.a(8)>patch_mask)return
                 if(.not.musical.and.(a(2)==g_voice.or.(any(a(2)==[g_reader,g_tread]).and.a(7)>1)))return
                 r%c(j)=chip(a(1),a(2),a(3),a(4),a(5),a(6),a(7),a(8))
              enddo
              do j=1,r%m
                 call numbers(6)
                 if(.not.ok) return
                 r%l(j)=lead(a(1),a(2),a(3),a(4),a(5),a(6))
              enddo
            end associate
         endif
         if(paper)then
            err='INVALID PAPER RECORD OR RESOURCE LIMIT'
            call numbers(1)
            if(.not.ok.or.a(1)>3*b%wiring%n+max_pockets.or.a(1)*55>len(data)-pos+1)return
            batches=a(1);amount=0
            if(batches>0)then
               allocate(b%wiring%stock(batches),stat=j)
               if(j/=0)return
            endif
            do j=1,batches
               call numbers(2)
               if(.not.ok)return
               associate(q=>b%wiring%stock(j))
                 q%owner=a(1);q%lane=a(2)
                 call take(2*max_pile*card_len+49)
                 if(.not.ok)return
                 if(.not.read_stock(s,q%parcel))return
                 amount=amount+96+weight_of(q%parcel)
                 if(amount>stock_budget)return
               end associate
            enddo
         else if(has_paper(b%wiring))then
            return
         endif
         if(.not.safe_layout(b)) return
         id=checkword(data(first:pos-1))
         err='RECORDING DOES NOT MATCH THIS BAY'
         call read_route(p%solution,'CREATOR')
         call read_route(p%computer,'COMPUTER')
         if(kind=='RUN'.and..not.allocated(p%solution%keys).and..not.allocated(p%computer%keys)) return
         if(.not.ok) return
         if(local) then
            call numbers(2)
            if(.not.ok.or.a(2)>1.or.a(1)>99999999) return
            p%best=a(1); p%found=a(2)
            call read_route(p%personal,'PLAYER')
            if(.not.ok) return
         endif
       end associate
    enddo
    err='DAMAGED FILE / CHECK THE ORIGINAL COPY'
    last=pos-1
    call take(24)
    if(.not.ok.or.pos/=len(data)+1.or.s/='END '//num(checkword(data(:last)))) return
    err='REPLAY DOES NOT FINISH THIS BAY / CHECK THE VERSION'
    do i=1,v%n
       associate(p=>v%bays(i))
         if(allocated(p%solution%keys)) then
            if(.not.check_route(p%plan,p%solution)) return
         endif
         if(allocated(p%computer%keys)) then
            if(.not.check_route(p%plan,p%computer)) return
         endif
         if(allocated(p%personal%keys)) then
            if(.not.check_route(p%plan,p%personal)) return
         endif
       end associate
    enddo
    err=''
  contains
    subroutine take(limit)
      integer limit,j
      s=''
      if(.not.ok) return
      ok=.false.
      if(pos>len(data)) return
      j=index(data(pos:min(len(data),pos+limit)),lf)
      if(j==0) return
      s=data(pos:pos+j-2); pos=pos+j
      if(len(s)>0) then
         if(s(len(s):)==' ') return
      endif
      ok=.true.
    end subroutine
    subroutine numbers(n,lo,hi)
      integer n,k,c,l,jnum,sgn
      integer,optional :: lo,hi
      a=0; call take(96)
      if(.not.ok)return
      ok=.false.;k=1;l=0;sgn=1
      do jnum=1,len(s)+1
         c=-16
         if(jnum<=len(s))c=ichar(s(jnum:jnum))-48
         if(c==-16)then
            if(l==0.or.(sgn<0.and.a(k)==0))return
            a(k)=sgn*a(k)
            if(jnum==len(s)+1)then
               ok=k==n;return
            endif
            if(k==n)return
            k=k+1;l=0;sgn=1
         else if(c==-3)then
            if(.not.sparse.or..not.present(lo).or.l/=0.or.sgn<0)return
            if(k<lo.or.k>hi)return
            sgn=-1
         else
            if(c<0.or.c>9.or.l>=merge(9,8,mixed.and.k==8.and.n==8))return
            if(l>0.and.a(k)==0)return
            a(k)=a(k)*10+c;l=l+1
         endif
      enddo
    end subroutine
    subroutine read_caption(meta)
      type(caption) meta
      call take(48); meta%name=s; ok=ok.and.printable(s).and.len_trim(s)>0
      call take(48); meta%author=s; ok=ok.and.printable(s)
      call take(120); meta%note=s; ok=ok.and.printable(s)
      call take(48); meta%tags=s; ok=ok.and.printable(s)
      call numbers(1); meta%rating=a(1); ok=ok.and.a(1)>=1.and.a(1)<=5
    end subroutine
    subroutine read_route(r,origin)
      character(*) origin
      type(input_run) r
      integer k,t,m
      character(:),allocatable :: prefix
      call take(max_ticks+36)
      if(.not.ok.or.s=='UNVERIFIED') return
      r%legacy_lift=.not.paper.and.vertical_lift(v%bays(i)%plan)
      if(paper.and.index(s,'V14 ')==1)then
         ok=.false.
         if(.not.vertical_lift(v%bays(i)%plan).or.has_paper(v%bays(i)%plan%wiring))return
         r%legacy_lift=.true.;s=s(5:)
      endif
      r%rechecked=index(s,'REPLAY ')==1
      prefix=merge('REPLAY ','DIRECT ',r%rechecked)//origin//' '//num(id)//' '
      if(kind=='RUN'.and.origin=='CREATOR'.and.index(s,'DIRECT PLAYER ')==1) then
         prefix='DIRECT PLAYER '//num(id)//' '
         r%rechecked=.true.
      endif
      k=len(prefix)
      ok=.false.
      if(len(s)<=k.or.len(s)>k+max_ticks) return
      if(s(:k)/=prefix) return
      r%keys=s(k+1:); ok=.true.
      m=0
      do t=1,len(r%keys)
         if(r%keys(t:t)=='3')m=m+1
      enddo
      if(m==0)return
      ok=paper.and.13*m<=len(data)-pos+1
      if(.not.ok)return
      allocate(r%events(m))
      do t=1,m
         call numbers(6)
         if(.not.ok)return
         call take(24)
         ok=ok.and.printable(s)
         if(.not.ok)return
         r%events(t)=handling(a(1),a(2),a(3),a(4),a(5),a(6),s)
      enddo
    end subroutine
  end subroutine
end module
