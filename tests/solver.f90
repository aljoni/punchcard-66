! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
program benchmark
  use studio
  use search
  implicit none
  type(layout) b
  type(input_run) result
  character(8) arg
  integer i,j,n,ceiling,found,perfect,goal,idx
  call get_command_argument(1,arg)
  ceiling=2; goal=all_tubes; idx=0
  if(arg/='') read(arg,*) ceiling
  call get_command_argument(2,arg)
  if(arg/='') read(arg,*) goal
  call get_command_argument(3,arg)
  if(arg/='') read(arg,*) idx
  found=0; perfect=0
  print *, 'BAY / STATUS / OBJECTIVES / MS / EXAMINED / NODES / BYTES / TICKS / TUBE'
  do i=1,19
     if(idx>0.and.i/=idx) cycle
     if(i<=12) then
        call template(b,i)
     else if(i<=15) then
        call example(b,i-12)
     else
        call example(b,1)
        select case(i)
        case(16)
           b%info%name='WALK'
           b%width=64
           do j=32,63
              call add_part(b,component(0,1,j,15))
           enddo
           b%obj(locate(b,29,14))%x=61
        case(17)
           b%info%name='VAULT'
           do j=2,14
              call add_part(b,component(0,1,19,j))
           enddo
        case(19)
           b%info%name='SEALED EXIT'
           do j=2,14
              call add_part(b,component(0,1,28,j))
           enddo
        case(18)
           b%info%name='STEPS'
           do j=11,14
              call add_part(b,component(0,1,16,j))
           enddo
           call add_part(b,component(0,2,13,12))
        end select
     endif
     call begin_search(b,goal,ceiling,0)
     if(search_status==invalid) error stop 'bad fixture'
     do while(search_status==busy)
        call search_slice(128)
     enddo
     n=0; result=input_run()
     if(search_status==solved) then
        result%keys=candidate; n=len(candidate)
        if(.not.check_route(b,result)) error stop 'invalid computer result'
        found=found+1; perfect=perfect+result%prize
        if(goal==all_tubes.and.result%prize/=1) error stop 'missing collectible'
     endif
     print '(i2,1x,a17,1x,8(i0,1x),a)',i,b%info%name(:17),search_status,best_tasks,search_ms,examined,&
            peak_nodes,budget_bytes,n,result%prize,trim(objective)
     if((i==17.or.i==19).and.search_status/=limited) error stop 'sealed vault'
     if(i==13.and.search_status/=solved) error stop 'night mail'
  enddo
  if(idx==0.and.ceiling==2.and.goal==all_tubes.and.perfect/=17) error stop 'standard benchmark regression'
  print *, 'SOLVED ',found,' TUBES ',perfect
end program
