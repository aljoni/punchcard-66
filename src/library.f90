! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
module card_library
  use deck_format
  implicit none
  integer,parameter :: slots=64
  type listing
     character(48) :: name=''
     integer :: count=0
     logical :: deck=.false.,present=.false.
  end type
  type(listing) :: directory(slots)
  type(volume),target :: job,reader
  type(page),pointer :: sheet=>null()
  integer :: verify_filter=0
  integer :: slot=0,which=1,order(slots),matches=0,pick=1,filter=0,selected_file=0
  integer :: toast_ticks=0,since_save=0,editor_sound=0
  character(72) :: toast=''
  logical :: dirty=.false.,alphabetical=.false.,recovery=.false.,load_ok=.false.,backup_copy=.false.
  character(:),allocatable :: root
contains
  subroutine tell(message)
    character(*) message
    toast=message; toast_ticks=155
  end subroutine
  function path_for(index_no) result(path)
    integer index_no
    character(:),allocatable :: path
    path=join(root,'slot-'//two(index_no)//'.p66')
    if(index_no==0) path=join(root,'recovery.p66')
  end function
  subroutine open_shelf
    character(:),allocatable :: pref
    root=''
    if(allocated(files%data)) root=join(files%data,'decks')
    if(len(root)==0) return
    recovery=exists(path_for(0)).or.exists(path_for(0)//'.bak')
    pref=load_text(join(root,'sort.cfg'))
    alphabetical=pref=='NAME'
  end subroutine
  subroutine read_index
    ! Read the cover only. Simulate proofs on demand when a volume is opened.
    integer i,j,k,m,u
    logical bak
    character(70) err
    character(:),allocatable :: text
    directory=listing(); matches=0; order=0
    do i=1,slots
       if(.not.exists(path_for(i)).and..not.exists(path_for(i)//'.bak')) cycle
       directory(i)%present=.true.; directory(i)%name='CHECK FILE '//two(i)
       text=load_text(path_for(i),max_file)
       if(text=='') text=load_text(path_for(i)//'.bak',max_file)
       j=index(text,lf)
       if(j>0) then
          k=j+index(text(j+1:),lf)
          m=k+index(text(k+1:),lf)
          if(k>j.and.m>k.and.m-k<=49) then
             directory(i)%deck=text(k-1:k-1)=='1'
             if(printable(text(k+1:m-1))) directory(i)%name=shown(text(k+1:m-1))
          endif
       endif
       if(filter==1.and.directory(i)%deck) cycle
       if(filter==2.and..not.directory(i)%deck) cycle
       if(verify_filter>0.and.view/=binder) then
          call read_slot(i,reader,err,bak)
          if(err/='') cycle
          if(deck_status(reader)/=verify_filter) cycle
       endif
       matches=matches+1; j=matches
       if(alphabetical) then
          do while(j>1)
             u=order(j-1)
             if(directory(u)%name<=directory(i)%name) exit
             order(j)=u; j=j-1
          enddo
       endif
       order(j)=i
    enddo
    pick=max(1,min(matches,pick))
  end subroutine
  subroutine preview_file
    character(72) err
    selected_file=0; load_ok=.false.; backup_copy=.false.
    if(matches==0) return
    selected_file=order(pick)
    call read_slot(selected_file,reader,err,backup_copy)
    load_ok=err==''
    if(.not.load_ok) call tell(err)
    if(backup_copy.and.load_ok) call tell('RECOVERED BACKUP / SAVE AS A COPY')
  end subroutine
  subroutine read_slot(idx,v,err,backup)
    integer idx
    type(volume) v
    character(*) err
    logical backup
    character(:),allocatable :: path
    path=path_for(idx); backup=.false.
    call unpack(load_text(path,max_file),v,.true.,err)
    if(err/=''.and.exists(path//'.bak')) then
       call unpack(load_text(path//'.bak',max_file),v,.true.,err)
       backup=err==''
    endif
  end subroutine
  subroutine browse
    call read_index
    call preview_file
    call show_screen(library)
  end subroutine
  logical function protected_write(path,bytes,replace)
    character(*) path,bytes
    character(:),allocatable :: old
    logical replace,had
    protected_write=.false.
    if(len(path)==0.or.len(bytes)==0.or.len(bytes)>max_file) return
    had=exists(path)
    if(had) then
       if(.not.replace) return
       old=load_text(path,max_file)
       if(len(old)==0) return
       if(old==bytes.and.len(old)==len(bytes)) then
          protected_write=.true.; return
       endif
       if(.not.store_text(path//'.bak',old,.true.)) return
    endif
    protected_write=store_text(path,bytes,had)
  end function
  subroutine clear_recovery
    integer i
    character(:),allocatable :: p
    p=path_for(0)
    do i=1,2
       if(exists(p)) call remove_file(p)
       p=p//'.bak'
    enddo
    recovery=exists(path_for(0)).or.exists(path_for(0)//'.bak')
  end subroutine
  subroutine changed
    if(.not.dirty) since_save=0
    dirty=.true.
  end subroutine
  logical function save_job(copy,auto)
    logical copy,auto
    integer idx
    save_job=.false.
    call tell('STORAGE UNAVAILABLE / TRY EXPORTING A COPY')
    if(.not.writing.or.files%blocked.or.len(root)==0) return
    if(.not.make_dir(root)) return
    if(job%n<1) then
       call tell('ADD AT LEAST ONE BAY BEFORE SAVING A DECK'); return
    endif
    idx=slot
    if(copy.or.idx==0) then
       do idx=1,slots
          if(.not.exists(path_for(idx)).and..not.exists(path_for(idx)//'.bak')) exit
       enddo
    endif
    if(auto) idx=0
    if(idx>slots) then
       call tell('LIBRARY FULL / EXPORT A COPY OR FREE A SLOT'); return
    endif
    if(.not.protected_write(path_for(idx),packed(job,'LOCAL'),auto.or.(idx==slot.and..not.copy))) return
    save_job=.true.; editor_sound=5; since_save=0
    if(auto) then
       call tell('AUTOSAVED / RECOVERY COPY READY'); recovery=.true.
    else
       dirty=.false.; slot=idx
       call clear_recovery
       call tell('SAVED IN CUSTOM DECKS / SLOT '//two(slot))
    endif
  end function
  subroutine erase_item
    character(:),allocatable :: path
    if(selected_file<=0.or.files%blocked.or..not.writing) return
    path=path_for(selected_file)
    if(exists(path//'.bak')) call remove_file(path//'.bak')
    if(exists(path)) call remove_file(path)
    call browse
    if(exists(path).or.exists(path//'.bak')) call tell('CANNOT DELETE / CHECK WRITE ACCESS')
  end subroutine
  subroutine import_file(path)
    character(*) path
    character(72) err
    logical ok
    call unpack(load_text(path,max_file),reader,.false.,err)
    if(err/='') then
       call tell(err)
       if(view==library) call preview_file
       return
    endif
    job=reader; slot=0; which=1; sheet=>job%bays(1)
    ok=save_job(.true.,.false.)
    if(ok) then
       filter=0; verify_filter=0; call read_index
       pick=max(1,findloc(order,slot,dim=1))
       call browse
       call tell('IMPORTED AS A NEW COPY / SLOT '//two(slot))
    else
       call changed
       call show_screen(merge(binder,workbench,job%collection))
    endif
  end subroutine
  function computer_export(p) result(bytes)
    type(page) p
    type(volume),save :: v
    character(:),allocatable :: bytes
    v%bays(1)=p
    v%bays(1)%solution=input_run(); v%bays(1)%personal=input_run()
    bytes=packed(v,'RUN')
  end function
  function export_bytes(v,run,idx) result(bytes)
    type(volume) v
    logical run
    integer idx
    character(:),allocatable :: bytes
    type(volume),save :: one
    bytes=''
    if(v%n<1.or.idx<1.or.idx>v%n) return
    if(run) then
       one%bays(1)=v%bays(idx)
       if(.not.allocated(one%bays(1)%personal%keys).and..not.allocated(one%bays(1)%solution%keys).and.&
          .not.allocated(one%bays(1)%computer%keys)) return
       bytes=packed(one,'RUN')
    else if(v%collection) then
       bytes=packed(v,'DECK')
    else
       bytes=packed(v,'BAY')
    endif
  end function
end module
