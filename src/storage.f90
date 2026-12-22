! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
module pc_storage
  use pc_files
  implicit none
  private
  public :: profile,discover,resolve,at_root,read_profile,write_profile,decode,encode,valid_campaign
  type place
    character(:),allocatable :: name
  end type
  type profile
    character(:),allocatable :: data,config
    type(place) :: legacy(3)
    logical :: portable=.false.,blocked=.false.
    character(56) :: message=''
  end type
  integer,parameter :: campaign_id=6601,settings_id=6602
contains
  subroutine at_root(db,folder)
    type(profile),intent(out) :: db
    character(*) folder
    db%data=folder
    db%config=folder
  end subroutine
  logical function absolute(path)
    character(*) path
    absolute=.false.
#ifdef PUNCHCARD_WINDOWS
    if(len(path)>=3) absolute=(path(2:2)==':'.and.index('/'//achar(92),path(3:3))>0) &
      .or.path(:2)==repeat(achar(92),2)
#else
    if(len(path)>0) absolute=path(1:1)=='/'
#endif
  end function

  subroutine resolve(db,base,home,data_home,config_home,known,local,user)
    type(profile),intent(out) :: db
    character(*) base,home,data_home,config_home,known,local,user
    character(:),allocatable :: root
    call at_root(db,'')
    if(.not.absolute(base)) return
    if(empty_file(join(base,'portable.flag'))) then
      call at_root(db,join(base,'userdata'))
      db%portable=.true.
      return
    endif
#ifdef PUNCHCARD_WINDOWS
    if(.not.absolute(known)) return
    call at_root(db,join(known,'Punchcard66'))
    if(absolute(local)) db%legacy(1)%name=join(join(local,'Punchcard66'),'progress.sav')
    if(absolute(home)) db%legacy(2)%name=join(join(join(home,'Library'),'Application Support'),'Punchcard66.sav')
    if(absolute(user).and.user/=home) db%legacy(3)%name=join(join(join(user,'Library'),'Application Support'),'Punchcard66.sav')
#elif defined(PUNCHCARD_LINUX)
    if(absolute(home)) then
      db%data=join(home,'.local/share/punchcard66')
      db%config=join(home,'.config/punchcard66')
      db%legacy(1)%name=join(home,'.punchcard66.sav')
      db%legacy(2)%name=join(home,'Library/Application Support/Punchcard66.sav')
    endif
    if(absolute(data_home)) db%data=join(data_home,'punchcard66')
    if(absolute(config_home)) db%config=join(config_home,'punchcard66')
#else
    if(.not.absolute(home)) return
    root=join(home,'Library/Application Support')
    call at_root(db,join(root,'Punchcard66'))
    db%legacy(1)%name=join(root,'Punchcard66.sav')
#endif
  end subroutine

  subroutine discover(db)
    type(profile),intent(out) :: db
    character(:),allocatable :: folder
    folder=basedir()
    if(.not.absolute(folder)) then
      call at_root(db,'')
      return
    endif
    ! No native profile lookup or migration under an opt-in portable flag.
    if(empty_file(join(folder,'portable.flag'))) then
      call at_root(db,join(folder,'userdata'))
      db%portable=.true.
      return
    endif
    call resolve(db,folder,environment('HOME'),environment('XDG_DATA_HOME'),environment('XDG_CONFIG_HOME'), &
         saved_games(),environment('LOCALAPPDATA'),environment('USERPROFILE'))
  end subroutine

  ! Strict decimal tokens. In particular, Fortran list-directed slash,
  ! null fields and repeat counts must never stand for valid save data.
  logical function decode(text,values)
    character(*) text
    integer,intent(out) :: values(:)
    integer i,k,d
    logical digits
    decode=.false.; values=0; k=0; digits=.false.
    do i=1,len(text)
      d=iachar(text(i:i))
      select case(d)
      case(9,10,13,32)
        digits=.false.
      case(48:57)
        if(.not.digits) k=k+1
        if(k>size(values)) return
        digits=.true.
        d=d-48
        if(values(k)>(huge(1)-d)/10) return
        values(k)=10*values(k)+d
      case default
        return
      end select
    enddo
    decode=k==size(values)
  end function
  logical function valid_campaign(a,b)
    integer a(:),b(:),i
    valid_campaign=.false.
    if(any(a<0).or.any(a>100000000).or.any(b<0).or.any(b>1)) return
    if(any(a==0.and.b/=0)) return
    do i=2,size(a)
      if(a(i)>0.and.a(i-1)==0) return
    enddo
    valid_campaign=.true.
  end function
  integer function checkword(words)
    integer words(:),i
    checkword=66
    do i=1,size(words)
      checkword=int(mod(257_8*checkword+words(i),2147483629_8))
    enddo
  end function
  function encode(tag,words) result(text)
    integer tag,words(:)
    character(:),allocatable :: text
    character(1024) line
    write(line,'(*(i0,1x))') tag,1,words,checkword([tag,1,words])
    text=trim(line)//achar(10)
  end function
  logical function unpack_record(text,tag,payload)
    character(*) text
    integer tag,payload(:),v(size(payload)+3)
    unpack_record=.false.
    if(.not.decode(text,v)) return
    if(v(1)/=tag.or.v(2)/=1) return
    if(checkword(v(:size(v)-1))/=v(size(v))) return
    payload=v(3:size(v)-1)
    unpack_record=.true.
  end function
  subroutine failure(db,reason)
    type(profile) db
    character(*),optional :: reason
    db%blocked=.true.
    db%message='SAVING UNAVAILABLE - CHECK FOLDER ACCESS'
    if(db%portable) db%message='PORTABLE SAVING UNAVAILABLE - CHECK FOLDER ACCESS'
    if(present(reason)) db%message=reason
  end subroutine
  subroutine read_profile(db,a,b,sound)
    type(profile) db
    integer,intent(out) :: a(:),b(:),sound
    integer i,n,game(2*size(a)),pref(1),v(2*size(a)+2),chosen(2*size(a)+2)
    character(:),allocatable :: campaign,settings,marker
    logical have_game,have_settings,found,ok,invalid
    a=0; b=0; sound=0; n=size(a); found=.false.; invalid=.false.
    if(len(db%data)==0.or.len(db%config)==0) then
      call failure(db)
      return
    endif
    campaign=join(db%data,'campaign.sav')
    settings=join(db%config,'settings.cfg')
    marker=join(db%data,'migration.done')
    have_game=exists(campaign)
    have_settings=exists(settings)
    if(have_game) then
      ok=unpack_record(load_text(campaign),campaign_id,game)
      if(ok) ok=valid_campaign(game(:n),game(n+1:))
      if(ok) then
        a=game(:n); b=game(n+1:)
      else
        call failure(db,'SAVE DAMAGED - SAVING OFF - SEE README')
      endif
    endif
    if(have_settings) then
      ok=unpack_record(load_text(settings),settings_id,pref)
      if(ok) ok=pref(1)==0.or.pref(1)==1
      if(ok) then
        sound=pref(1)
      else
        call failure(db,'SETTINGS DAMAGED - SAVING OFF - SEE README')
      endif
    endif
    if(db%blocked) return
    if(.not.have_game.and..not.db%portable.and..not.exists(marker)) then
      do i=1,size(db%legacy)
        if(.not.allocated(db%legacy(i)%name)) cycle
        if(.not.exists(db%legacy(i)%name)) cycle
        ok=decode(load_text(db%legacy(i)%name),v)
        if(ok) ok=v(1)==1966.and.(v(2)==0.or.v(2)==1).and.valid_campaign(v(3:n+2),v(n+3:))
        if(.not.ok) then
          invalid=.true.
          cycle
        endif
        if(found) then
          if(any(v/=chosen)) then
            call failure(db,'LEGACY SAVE CONFLICT - SAVING OFF - SEE README')
            return
          endif
        endif
        chosen=v
        found=.true.
      enddo
      if(found) then
        a=chosen(3:n+2); b=chosen(n+3:)
        if(.not.have_settings) sound=chosen(2)
      else if(invalid) then
        call failure(db,'LEGACY SAVE DAMAGED - SAVING OFF - SEE README')
        return
      endif
    endif
    if(.not.probe(db%data)) goto 80
    if(db%config/=db%data) then
      if(.not.probe(db%config)) goto 80
    endif
    ! Settings first. A crash before publishing the campaign still
    ! permits re-import. Every commit verifies bytes before and after.
    if(.not.have_settings) then
      if(.not.store_text(settings,encode(settings_id,[sound]),.false.)) goto 80
    endif
    if(.not.have_game) then
      if(.not.store_text(campaign,encode(campaign_id,[a,b]),.false.)) goto 80
    endif
    if(.not.db%portable.and..not.exists(marker)) then
      if(.not.store_text(marker,'1'//achar(10),.false.)) goto 80
    endif
    return
80  call failure(db)
  end subroutine

  subroutine write_profile(db,a,b,sound,preferences)
    type(profile) db
    integer a(:),b(:),sound
    logical preferences,ok
    character(:),allocatable :: file,text
    if(db%blocked) return
    if(preferences) then
      if(sound<0.or.sound>1) goto 80
      file=join(db%config,'settings.cfg')
      text=encode(settings_id,[sound])
      ok=make_dir(db%config)
    else
      if(.not.valid_campaign(a,b)) goto 80
      file=join(db%data,'campaign.sav')
      text=encode(campaign_id,[a,b])
      ok=make_dir(db%data)
    endif
    if(.not.ok) goto 80
    if(store_text(file,text,.true.)) return
80  call failure(db)
  end subroutine
end module
