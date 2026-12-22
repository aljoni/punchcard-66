! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! Proofs live with their exact board. Old tapes are candidates only.
module proofs
  use card_library
  use search
  implicit none
  integer :: revision=0,check_revision=0,recheck_delay=0,proof_source=0,proof_at=0
  type(inventory) :: probe_paper
  type(paper_tape) :: probe_journal
  integer :: proof_hand=0
  integer :: failure_tick=0,stalled_at=0,probe_regs(nreg),probe_drop(0:2),solver_budget=2,solver_goal=1
  integer(8),allocatable :: probe_bits(:)
  logical :: failed_computer=.false.
  type(input_run) :: prior_run(2),failure
contains
  subroutine cancel_checks
    revision=revision+1
    proof_at=0; proof_source=0; recheck_delay=0; failure_tick=0
    failure=input_run(); stalled_at=0
    search_status=idle; examined=0; search_ms=0; total_tasks=0; best_tasks=0
  end subroutine
  subroutine new_checks
    call stop_search
    call cancel_checks
    prior_run=input_run()
  end subroutine
  subroutine invalidate
    call cancel_checks
    if(allocated(sheet%solution%keys)) prior_run(1)=sheet%solution
    if(allocated(sheet%computer%keys)) prior_run(2)=sheet%computer
    sheet%solution=input_run(); sheet%computer=input_run()
    sheet%personal=input_run(); sheet%best=0; sheet%found=0
    if(allocated(prior_run(1)%keys).or.allocated(prior_run(2)%keys)) then
       recheck_delay=32; check_revision=revision
    endif
  end subroutine
  subroutine validate_slice
    integer m,i,s,limit
    if(recheck_delay==0.or.revision/=check_revision) return
    if(recheck_delay>1) then
       recheck_delay=recheck_delay-1; return
    endif
    if(proof_source==0) then
       if(fault(sheet%plan)/='') then
          recheck_delay=0; return
       endif
       proof_source=1
    endif
    do while(proof_source<=2)
       if(allocated(prior_run(proof_source)%keys)) exit
       proof_source=proof_source+1
    enddo
    if(proof_source>2) then
       recheck_delay=0; return
    endif
    ! Rebuild the immutable wiring. A preview may have redrawn since
    ! the preceding slice. Keep registers and the 900-frame tape in sync.
    call install_layout(sheet%plan)
    if(memory_error)then
       recheck_delay=0;call tell('LOW MEMORY / COULD NOT CHECK REPLAY');return
    endif
    if(proof_at==0) then
       call begin_tape
       if(memory_error)then
          recheck_delay=0;call tell('LOW MEMORY / COULD NOT CHECK REPLAY');return
       endif
       stalled_at=0;proof_hand=0
    else
       if(allocated(probe_paper%bin))then
          freight=probe_paper;journal=probe_journal
       endif
       regs=probe_regs;falling=probe_drop
       if(rack%n>0) call restore_board(probe_bits)
    endif
    associate(r=>prior_run(proof_source))
      limit=len(r%keys)
      do i=1,360
         proof_at=proof_at+1
         m=index(alphabet,r%keys(proof_at:proof_at))-1
         if(.not.route_step(r%keys(proof_at:proof_at),s,r%events,proof_hand))then
            stalled_at=proof_at;limit=proof_at;exit
         endif
         if(dead/=0.and.stalled_at==0) stalled_at=proof_at
         if(won==1.or.proof_at==limit) exit
      enddo
      probe_paper=freight
      if(allocated(freight%bin))probe_journal=journal
      probe_regs=regs;probe_drop=falling
      if(rack%n>0) probe_bits=bits
      if(revision/=check_revision) return
      if(won==1) then
         if(proof_source==1) then
            sheet%solution=input_run(r%keys(:proof_at),tube,.true.)
            if(proof_hand>0)sheet%solution%events=r%events(:proof_hand)
         else
            sheet%computer=input_run(r%keys(:proof_at),tube,.true.)
            if(proof_hand>0)sheet%computer%events=r%events(:proof_hand)
         endif
         call tell('PREVIOUS INPUTS STILL WORK / REPLAY VERIFIED')
         call changed
      else if(proof_at==limit) then
         failure=r; failure_tick=merge(stalled_at,limit,stalled_at>0)
         failed_computer=proof_source==2
         call tell('PREVIOUS RUN FAILED / OPEN SOLVE TO INSPECT OR SEARCH')
      else
         return
      endif
    end associate
    proof_source=proof_source+1; proof_at=0
    if(proof_source>2) recheck_delay=0
  end subroutine
  integer function benchmark_time()
    benchmark_time=max_ticks+1
    if(allocated(sheet%solution%keys)) benchmark_time=min(benchmark_time,len(sheet%solution%keys))
    if(allocated(sheet%computer%keys)) benchmark_time=min(benchmark_time,len(sheet%computer%keys))
    if(allocated(sheet%personal%keys)) benchmark_time=min(benchmark_time,len(sheet%personal%keys))
    if(benchmark_time>max_ticks) benchmark_time=0
  end function
  subroutine search_start
    integer baseline
    baseline=benchmark_time()
    if(solver_goal==faster.and.baseline==0) then
       call tell('FIND A RUN FIRST TO SET A TIME TO BEAT'); return
    endif
    proof_at=0
    call begin_search(sheet%plan,solver_goal,solver_budget,baseline)
  end subroutine
  subroutine solve_tick
    type(input_run) r
    if(search_status/=busy) return
    call search_slice(256)
    if(search_status/=solved) return
    r%keys=candidate
    if(.not.check_route(sheet%plan,r)) then
       search_status=limited; objective='CHECK FAILED / NO RESULT'; return
    endif
    sheet%computer=r
    prior_run(2)=input_run()
    editor_sound=5
    call changed
  end subroutine
end module
