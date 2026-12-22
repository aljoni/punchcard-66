! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! No test ever opens a system save. The executable is copied beneath a
! fresh fixture directory. Only path discovery uses actual OS APIs.
program storage_checks
  use pc_files
  use pc_storage
  implicit none
  type(profile) db,other
  character(:),allocatable :: base,dir,home,old,game,cfg,root,original,flag,bad,marker
  character(24) mode
  integer a(12),b(12),m,checks,i,j,n,values(2)
  logical ok
  checks=0
  base=basedir()
  if(index(base,'pc66-fixture')==0) error stop 'Run via make test-storage'
  call get_command_argument(1,mode)
  if(mode=='readonly') then
    call discover(db)
    call require(db%portable,'read-only flag')
    call read_profile(db,a,b,m)
    if(.not.db%blocked) then
      a(1)=1200
      call write_profile(db,a,b,m,.false.)
    endif
    call require(db%blocked.and.index(db%message,'PORTABLE')>0,'failed write is visible')
    call require(load_text(join(db%data,'campaign.sav'))==sample(231),'last good copy preserved')
    print '(a)', 'PASS  read-only portable destination and last known-good copy'
    stop
  endif
  call require(index(base,' ')>0.and.index(base,'中央')>0,'UTF-8 executable path')
  root=join(base,'profile data - 東京')
  home=join(root,'user')
  flag=join(base,'portable.flag')
  call discover(other)
  call require(.not.other%portable,'standard mode')
#ifdef PUNCHCARD_WINDOWS
  call require(len(saved_games())>3,'Saved Games API')
  call require(other%data==join(saved_games(),'Punchcard66'),'OS known folder')
  call paths(db,home)
  call require(db%data==join(join(home,'Saved Games'),'Punchcard66'),'relocated profile')
  n=3
#elif defined(PUNCHCARD_LINUX)
  call paths(db,home)
  call require(db%data==join(home,'.local/share/punchcard66'),'default Linux data')
  call require(db%config==join(home,'.config/punchcard66'),'default Linux configuration')
  call resolve(db,base,home,'relative','~/cfg','','','')
  call require(db%data==join(home,'.local/share/punchcard66'),'relative XDG data rejected')
  call require(db%config==join(home,'.config/punchcard66'),'relative XDG config rejected')
  call resolve(db,base,'',join(home,'custom data'),join(home,'custom config'),'','','')
  call require(db%data==join(home,'custom data/punchcard66'),'custom XDG data')
  call require(db%config==join(home,'custom config/punchcard66'),'custom XDG config')
  call read_profile(db,a,b,m)
  call require(exists(join(db%config,'settings.cfg')).and..not.exists(join(db%data,'settings.cfg')),'separate preferences')
  call require(other%data==join(environment('XDG_DATA_HOME'),'punchcard66'),'real XDG data environment')
  call require(other%config==join(environment('XDG_CONFIG_HOME'),'punchcard66'),'real XDG config environment')
  n=2
#else
  call paths(db,home)
  call require(db%data==join(home,'Library/Application Support/Punchcard66'),'Application Support')
  n=1
#endif
  call resolve(db,base,'','','','','','')
  call read_profile(db,a,b,m)
  call require(db%blocked,'missing home or known folder')
  call resolve(db,base,'relative','bad','bad','relative','','')
  call read_profile(db,a,b,m)
  call require(db%blocked,'invalid profile paths')
  call paths(db,home)
  call read_profile(db,a,b,m)
  call require(.not.db%blocked.and.all(a==0).and.all(b==0).and.m==0,'blank first launch')
  game=join(db%data,'campaign.sav'); cfg=join(db%config,'settings.cfg')
  call require(exists(game).and.exists(cfg),'files created')
  call require(.not.exists(join(db%data,'replays')).and..not.exists(join(db%data,'decks')),'no speculative directories')
  a(1)=231; b(1)=1; m=1
  call write_profile(db,a,b,m,.false.)
  call write_profile(db,a,b,m,.true.)
  original=load_text(game)
  call require(original==sample(231),'encoded record')
  call require(.not.store_text(game,sample(599),.false.),'no clobber')
  call put(game//'.tmp-interrupted','6601 1 333')
  call read_profile(db,a,b,m)
  call require(a(1)==231.and.b(1)==1.and.m==1,'interrupted write ignored')
  call require(.not.decode('1,2',values),'commas')
  call require(.not.decode('1 /',values),'slash')
  call require(.not.decode('1 2147483648',values),'overflow')
  call require(.not.decode('1 2 3',values),'extra fields')
  call require(.not.decode('1 -2',values),'negative')
  call require(.not.decode('1'//achar(0)//'2',values),'NUL')
  a=0; b=0; a(3)=42
  call require(.not.valid_campaign(a,b),'gaps in progression')
  a=0; b(1)=1
  call require(.not.valid_campaign(a,b),'tube without clear')
  a(1)=1; b(1)=2
  call require(.not.valid_campaign(a,b),'tube range')
  do i=1,n
    dir=join(root,'legacy-'//char(48+i))
    call paths(db,dir)
    old=db%legacy(i)%name
    call put(old,legacy(274))
    call read_profile(db,a,b,m)
    call require(.not.db%blocked.and.a(1)==274.and.a(2)==550.and.b(2)==1.and.m==1,'legacy read')
    game=join(db%data,'campaign.sav'); marker=join(db%data,'migration.done')
    call require(exists(marker).and.load_text(old)==legacy(274),'legacy backup')
    a(1)=189; m=0
    call write_profile(db,a,b,m,.false.)
    call write_profile(db,a,b,m,.true.)
    call paths(db,dir)
    call read_profile(db,a,b,m)
    call require(a(1)==189.and.b(2)==1.and.m==0,'repeat launch preserves personal bests')
    call remove_file(marker)
    call read_profile(db,a,b,m)
    call require(a(1)==189.and.m==0.and.exists(marker),'existing destination takes precedence')
    call remove_file(game)
    call read_profile(db,a,b,m)
    call require(all(a==0).and.all(b==0).and.m==0,'reset never reimports')
  enddo
  if(n>1) then
    call paths(db,join(root,'conflict'))
    call put(db%legacy(1)%name,legacy(274)); call put(db%legacy(2)%name,legacy(305))
    call read_profile(db,a,b,m)
    call require(db%blocked.and..not.exists(join(db%data,'campaign.sav')),'conflicting legacy candidates')
  endif
  do j=1,4
    call paths(db,join(root,'invalid-'//char(48+j)))
    bad=legacy(274)
    if(j==1) bad='1966 1 123'
    if(j==2) bad(1:4)='1234'
    if(j==3) bad(6:6)='3'
    if(j==4) bad(8:10)='-20'
    call put(db%legacy(1)%name,bad)
    call read_profile(db,a,b,m)
    call require(db%blocked.and.all(a==0),'damaged legacy rejected')
  enddo
  do j=1,3
    call paths(db,join(root,'broken-'//char(48+j)))
    call put(db%legacy(1)%name,legacy(274))
    game=join(db%data,'campaign.sav')
    bad=sample(231)
    if(j==1) bad=bad(:10)
    if(j==2) bad(8:8)='9'
    if(j==3) bad(6:6)='2'
    call put(game,bad)
    call read_profile(db,a,b,m)
    call write_profile(db,a,b,m,.false.)
    call require(db%blocked.and.all(a==0).and.load_text(game)==bad,'corrupt current save preserved')
  enddo
  call paths(db,join(root,'bad-settings'))
  call put(join(db%config,'settings.cfg'),encode(6602,[3]))
  call read_profile(db,a,b,m)
  call require(db%blocked.and.m==0,'invalid preferences')
  call paths(db,home)
  game=join(db%data,'campaign.sav')
  call require(load_text(game)==original,'standard still intact')
  call put(flag,'not empty')
  call paths(db,home)
  call require(.not.db%portable,'nonempty flag ignored')
  call remove_file(flag)
  call require(empty_file(join(base,'switch')),'empty fixture flag')
  call activate
  call discover(other)
  call require(other%portable.and.other%data==join(base,'userdata'),'actual path from unrelated cwd')
  call paths(db,home)
  call read_profile(db,a,b,m)
  call require(db%portable.and.all(a==0).and.m==0,'portable isolation')
  call require(.not.allocated(db%legacy(1)%name),'no portable migration')
  a(1)=231; b(1)=1
  call write_profile(db,a,b,m,.false.)
  call require(.not.db%blocked.and.load_text(game)==original,'standard save unchanged')
  call remove_file(flag)
  call paths(db,home)
  call read_profile(db,a,b,m)
  call require(.not.db%portable.and.m==1.and.a(1)==231,'normal mode restored')
  call require(load_text(join(other%data,'campaign.sav'))==sample(231),'portable data remains')
  call activate
  call require(exists(flag),'flag restored for read-only test')
  print '(a,i0,a,i0)', 'PASS  storage checks ',checks,'  legacy paths ',n
contains
  subroutine activate
    use iso_c_binding
    interface
      logical(c_bool) function copy_file(from,to) bind(c,name="SDL_CopyFile")
        import
        character(c_char) from(*),to(*)
      end function
    end interface
    call require(copy_file(join(base,'switch')//c_null_char,flag//c_null_char).eqv..true.,'create flag')
  end subroutine
  subroutine paths(p,h)
    type(profile) p
    character(*) h
    call resolve(p,base,h,'','',join(h,'Saved Games'),join(h,'Local'),join(h,'Profile'))
  end subroutine
  subroutine put(path,text)
    character(*) path,text
    integer pos
    pos=max(index(path,'/',back=.true.),index(path,achar(92),back=.true.))
    if(.not.make_dir(path(:pos-1))) error stop 'fixture directory'
    if(.not.store_text(path,text,.true.)) error stop 'fixture file'
  end subroutine
  function legacy(first) result(s)
    integer first,items(26)
    character(:),allocatable :: s
    character(1024) line
    items=0; items(1:4)=[1966,1,first,550]; items(16)=1
    write(line,'(*(i0,1x))') items
    s=trim(line)//achar(13)//achar(10)
  end function
  function sample(first) result(s)
    integer first,items(24)
    character(:),allocatable :: s
    items=0; items(1)=first; items(13)=1
    s=encode(6601,items)
  end function
  subroutine require(condition,reason)
    logical condition
    character(*) reason
    checks=checks+1
    if(condition) return
    print *,reason
    error stop 'storage check failed'
  end subroutine
end program
