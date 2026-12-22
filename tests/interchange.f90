! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
program interchange
  use deck_format
  implicit none
  type(volume) a,b
  integer i,j,k,m,n,checks,trace(nreg,max_ticks),s,mask,total
  character(80) err
  character(:),allocatable :: data,bad
  checks=0; total=0
  do i=1,nroom
     associate(p=>a%bays(1))
       call template(p%plan,i)
       call require(fault(p%plan)=='','template structure')
       p%solution%keys=''
       n=0
       do j=offset(i),offset(i+1)-1
          mask=mod(records(j),16); m=mask+1
          p%solution%keys=p%solution%keys//repeat(alphabet(m:m),records(j)/16)
          do k=1,records(j)/16
             call cycle(mod(mask,4)-1,ibits(mask,2,1),ibits(mask,3,1))
             n=n+1; trace(:,n)=regs
          enddo
       enddo
       data=packed(a,'BAY')
       call unpack(data,b,.false.,err)
       call require(err==''.and.won==1.and.tube==1,'template verified')
       call require(packed(b,'BAY')==data,'round trip')
       call install_layout(b%bays(1)%plan)
       call begin_tape
       do j=1,n
          call advance(index(alphabet,p%solution%keys(j:j))-1,s)
          call require(all(regs==trace(:,j)),'all 30 registers identical')
       enddo
       total=total+n
       a%bays(1)%solution%keys='2222'
       call unpack(packed(a,'BAY'),b,.false.,err)
       call require(err/='','false completion')
     end associate
  enddo
  a%bays(1)%solution%keys=repeat('1',max_ticks+1)
  call unpack(packed(a,'BAY'),b,.false.,err)
  call require(err/='','oversized replay')
  a%bays(1)%solution=input_run()
  a%bays(1)%plan%obj(1)%serial=a%bays(1)%plan%obj(2)%serial
  call unpack(packed(a,'BAY'),b,.false.,err)
  call require(err/='','duplicate component identity')
  call template(a%bays(1)%plan,1)
  a%bays(1)%plan%width=65
  call unpack(packed(a,'BAY'),b,.false.,err)
  call require(err/='','width bound')
  a%bays(1)%plan%width=32
  a%bays(1)%plan%obj(1)%k=17
  call unpack(packed(a,'BAY'),b,.false.,err)
  call require(err/='','unknown device')
  bad='P66 BAY 1 1'//lf//'1 1 0'//lf//'TITLE'//repeat(lf,4)//'1'//lf//'32 1 999 945'//lf
  call unpack(bad,b,.false.,err)
  call require(index(err,'INVALID BAY')>0,'count rejected before indexing')
  bad='P66 DECK 1 1'//lf//'13 1 1'//lf//'BAD'//lf
  call unpack(bad,b,.false.,err)
  call require(index(err,'DECK SIZE')>0,'campaign limit')
  call require(total==7916,'all campaign ticks')
  do i=1,len(data),19
     call unpack(data(:i-1),b,.false.,err)
     call require(err/='','truncated stream')
  enddo
  bad=data; bad(11:11)='9'
  call unpack(bad,b,.false.,err)
  call require(err/='','unknown simulation')
  call unpack(repeat(' ',max_file+1),b,.false.,err)
  call require(err/='','size bound')
  call require(.not.printable(achar(192)//achar(175)),'overlong')
  call require(.not.printable(achar(237)//achar(160)//achar(128)),'surrogate')
  call require(.not.printable(achar(0)),'nul')
  call require(printable('中央 - café'),'unicode')
  print '(a,i0,a,i0)','PASS interchange checks ',checks,'  identical ticks ',total
contains
  subroutine require(pass,name)
    logical pass
    character(*) name
    if(.not.pass) error stop name
    checks=checks+1
  end subroutine
end program
