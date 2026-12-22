! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
  function stock_text(b) result(s)
    type(bundle),intent(in) :: b
    character(:),allocatable :: s,bytes
    integer i,j
    bytes=b%title//serial_stock(b)
    allocate(character(1+2*len(bytes))::s)
    s(1:1)=achar(48+b%form)
    do i=1,len(bytes)
       j=ichar(bytes(i:i))/16+1;s(2*i:2*i)=alphabet(j:j)
       j=mod(ichar(bytes(i:i)),16)+1;s(2*i+1:2*i+1)=alphabet(j:j)
    enddo
  end function
  logical function read_stock(s,b)
    character(*),intent(in) :: s
    type(bundle),intent(out) :: b
    integer n,i,j,k,stat
    character(:),allocatable :: bytes
    read_stock=.false.
    if(len(s)<51.or.mod(len(s),2)==0)return
    b%form=ichar(s(1:1))-48
    if(b%form<1.or.b%form>3)return
    n=(len(s)-49)/2
    if(b%form==card_form)then
       if(mod(n,card_len)/=0.or.n/card_len>max_pile)return
       b%n=n/card_len
    else
       if(n>max_roll)return
       b%n=n
    endif
    allocate(character(n+24)::bytes,stat=stat)
    if(stat/=0)return
    do i=1,n+24
       j=index(alphabet,s(2*i:2*i));k=index(alphabet,s(2*i+1:2*i+1))
       if(min(j,k)==0)return
       bytes(i:i)=achar(16*(j-1)+k-1)
    enddo
    b%title=bytes(:24)
    if(.not.printable(b%title))return
    b%raw=bytes(25:)
    if(b%form==card_form)then
       do i=0,b%n-1
          j=i*card_len
          if(.not.printable(b%raw(j+121:j+136)).or..not.printable(b%raw(j+137:j+160)))return
       enddo
    endif
    read_stock=.true.
  end function
  function wrapping(b) result(s)
    type(bundle) b
    character(:),allocatable :: s
    s='P66 PAPER 1'//lf//stock_text(b)//lf
    s=s//'END '//num(checkword(s))//lf
  end function
  logical function unwrap(data,b)
    character(*) data
    type(bundle),intent(out) :: b
    integer i
    unwrap=.false.
    if(len(data)<69.or.len(data)>2*max_pile*card_len+100)return
    if(data(:12)/='P66 PAPER 1'//lf)return
    i=index(data(13:),lf)+12
    if(i<=12.or.i>=len(data))return
    if(data(i+1:)/='END '//num(checkword(data(:i)))//lf)return
    if(data(len(data):)/=lf)return
    unwrap=read_stock(data(13:i-1),b)
  end function
  integer function extra_run(r)
    type(input_run) r
    extra_run=0
    if(allocated(r%events))extra_run=90*size(r%events)
  end function
