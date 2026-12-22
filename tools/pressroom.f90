! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! Record genuine 1024 x 576 upload buffers from a throwaway desk.
program pressroom
  use display
  use controller
  implicit none
  logical ok,animate
  integer i,j,n
  integer(8) :: samples=0
  type(monitor_card) desk_fx
  character(10) arg
  call get_command_argument(1,arg)
  animate=arg=='motion'
  writing=.false.;root=''
  call surface(.false.,ok);call start(1);call show_screen(title)
  call movie('punching',1)
  call photo('front',1)
  call action(1900);call photo('paper',1)
  call action(1302)
  call photo('floor',1);call linger(12)
  call open_stock;call photo('bag',1);call linger(18);call paper_action(3)
  call photo('blank',1);call linger(12)
  call point_mouse(58,75,1,1,1);call point_mouse(58,75,1,-1,1);call linger(12)
  call point_mouse(58,93,1,1,1);call point_mouse(58,93,1,-1,1)
  call photo('key',1);call linger(19)
  call close_stock
  do j=1,50
     held(right)=.true.;call step_game;call snap(j)
  enddo
  held=.false.;call open_stock;call paper_action(11);call linger(15)
  call paper_action(14);call linger(16);call photo('load',1)
  call close_stock
  do j=1,192
     held(right)=.true.;held(space)=px>=21*tile+160.and.px<26*tile
     call step_game;call snap(j)
     if(won==1)exit
  enddo
  held=.false.
  if(won/=1.or.tube/=1)error stop 'floor recording'
  call finish_movie;call exit_custom
  call action(1304);call open_stock;call photo('stack',1);call close_stock;call exit_custom
  call action(1308);call solution
  call movie('programme',3)
  do j=1,818
     if(.not.watching)exit
     call step_game
     if(j==109)call photo('generation',1)
     if(j==390)call photo('plant',3)
     call snap(j)
  enddo
  call finish_movie
  call exit_custom;call show_screen(patch_menu);paper_examples=.true.
  call photo('machines',1)
  do i=1,10
     call action(1910+i);call paint
     if(i==1.or.i==4.or.i==7)then
        call open_stock
        if(i==4)then
           call paper_action(6);call paper_action(4);call photo('pins',1)
        else
           call paper_action(3)
           if(i==1)then
              hole_col=7;hole_row=7
              call photo('card',1);call photo('crt',3);call photo('amber',5)
              call photo('lcd',6);call photo('vfd',9)
              call photo('green',4);call photo('plasma',8);call photo('soft',2)
              call photo('modern',10);call photo('early',7)
              desk_fx%own=cards(:,9);desk_fx%own(22)=7
              call photo('custom',custom_slot)
              call paper_action(37);call photo('zoom',1)
           else
              call paper_action(37);call paper_action(37);call photo('tape',1)
           endif
        endif
        call close_stock
     endif
     call run_panel
     if(i==4.or.i==7)call movie('machine'//two(i),1)
     do j=1,merge(1080,176,i==4.or.i==5)
        call run_logic
        if(j==139)call photo('board'//two(i),1)
        if(i==4.or.i==7)call snap(j)
     enddo
     if(i==4.or.i==7)call finish_movie
     if(i==4.or.i==5.or.i==7)then
        call open_stock;call next_machine(1);call photo('stock'//two(i),1)
        call close_stock
     endif
     call action(sim_edit)
  enddo
contains
  subroutine linger(frames)
    integer frames,idx
    do idx=1,frames
       if(paper_open)call step_game
       call snap(4*idx)
    enddo
  end subroutine
  subroutine draw_frame(unit)
    integer unit,r
    call paint
    ! Motion samples every fourth tick. Supply real intervals to phosphor
    ! decay and LCD response even when capturing faster than wall time.
    samples=samples+1
    call fx_process(samples*1000000000_8/15)
    if(fx_active)then
       write(unit)fx_pixels
    else
       do r=0,575
          write(unit)(pic(n/2,r/2),n=0,1023)
       enddo
    endif
  end subroutine
  subroutine photo(name,slot)
    character(*) name
    integer slot
    if(animate)return
    desk_fx%slot=slot;call cut_video
    call fx_prepare(desk_fx,1024,576,.false.,ok)
    open(19,file='build/'//name//'.raw',access='stream',form='unformatted',status='replace')
    call draw_frame(19);close(19)
  end subroutine
  subroutine movie(name,slot)
    character(*) name
    integer slot
    if(.not.animate)return
    desk_fx%slot=slot;call cut_video
    call fx_prepare(desk_fx,1024,576,.false.,ok)
    open(20,file='build/'//name//'.bgr0',access='stream',form='unformatted',status='replace')
  end subroutine
  subroutine snap(j)
    integer j
    if(animate.and.mod(j,4)==0)call draw_frame(20)
  end subroutine
  subroutine finish_movie
    if(animate)close(20)
  end subroutine
end program
