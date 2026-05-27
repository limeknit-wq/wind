 

 -- P_SY_메뉴사용자검색 'MN02020105','0000000000','M213571','','','N' 

CREATE proc [dbo].[P_SY_메뉴사용자검색]
 @메뉴코드  varchar(10) = '' ,
 @점포코드  varchar(10) = '' ,
 @사원코드  varchar(10) = '' ,
 @사원명    varchar(30) = '' ,
 @권한코드  varchar(10) = '' ,
 @메뉴여부  varchar(1) = ''  -- 'N':메뉴부여자만, Y:미부여자
as
  set nocount on

  set @메뉴여부 = isnull(@메뉴여부,'N')
  set @사원코드 = isnull(@사원코드,'')
  set @사원명   = isnull(@사원명,'')
  set @권한코드 = isnull(@권한코드,'')


  -- drop table #tmp_메뉴
  select * into #tmp_메뉴
    from (

     -- 개별 사용자에 체크된 메뉴가져오기
      select a.사원코드, a.사원명, a.직급명_new as 직급, a.권한명, a.재직구분명, a.입사일자, a.소속조직명, c2.사원명 as 권한부여자, c.EDT_DATE as 권한부여일,C.CD_PROGRAM as 메뉴코드
	    from 사원마스터v a
	    inner join  F_ORG_TopDown(@점포코드) OG on a.직상점포코드 = OG.점포코드 
		INNER JOIN SY_USER_MNU C(nolock) ON a.사원코드 = C.NO_EMP and C.CD_PROGRAM = @메뉴코드 and C.YN_USE ='1'
		INNER JOIN SY_MENU_MST B(nolock) ON C.CD_PROGRAM = B.CD_PROGRAM  and B.YN_USE = '1' 
		inner join 사원마스터 C2(nolock) on c.EDT_NOEMP = C2.사원코드 
		 

	union 
	-- 그룹메뉴권한체크..
	   select a.사원코드, a.사원명, a.직급명_new as 직급, a.권한명, a.재직구분명, a.입사일자, a.소속조직명, c2.사원명 as 권한부여자, c.EDT_DATE as 권한부여일,C.CD_PROGRAM as 메뉴코드
	    from 사원마스터v a
	    inner join  F_ORG_TopDown(@점포코드) OG on a.직상점포코드 = OG.점포코드 
		INNER JOIN SY_GROUP_MNU C(nolock) ON a.권한코드 = C.CD_AUTHORITY and C.CD_PROGRAM = @메뉴코드 and C.YN_USE ='1' 
		INNER JOIN SY_MENU_MST B(nolock) ON C.CD_PROGRAM = B.CD_PROGRAM  and B.YN_USE = '1' and C.CD_PROGRAM not like 'MN0202%' -- 사업단 게시판 제외
		inner join 사원마스터 C2(nolock) on c.EDT_NOEMP = C2.사원코드 
		 
	union 

    -- 사업단게시판 가져오기 2 ---------------------------------- 
	  select a.사원코드, a.사원명, a.직급명_new as 직급, a.권한명, a.재직구분명, a.입사일자, a.소속조직명, c2.사원명 as 권한부여자, c.EDT_DATE as 권한부여일,C.CD_PROGRAM as 메뉴코드
	    from 사원마스터v a
	    inner join  F_ORG_TopDown(@점포코드) OG on a.직상점포코드 = OG.점포코드 
		INNER JOIN SY_GROUP_MNU C(nolock) ON a.권한코드 = C.CD_AUTHORITY and C.CD_PROGRAM = @메뉴코드 and C.YN_USE ='1'
		INNER JOIN SY_MENU_MST B(nolock) ON C.CD_PROGRAM = B.CD_PROGRAM  and B.YN_USE = '1' and a.사업단 = B.BTN_NAM_20  --  BTN_NAM_20 : 해당사업단게시판..
		                                     and B.CD_PROGRAM like 'MN0202%' -- 사업단 게시판만 별도로 가져오기.  
		inner join 사원마스터 C2(nolock) on c.EDT_NOEMP = C2.사원코드 

		 
	 
 ) A
  
  
  if @메뉴여부 = 'N'  -- 'N':메뉴부여자만
   select '0' CHK, mn.* from 사원마스터v a
      inner join  F_ORG_TopDown(@점포코드) OG on a.직상점포코드 = OG.점포코드     
      left outer join  #tmp_메뉴 mn on a.사원코드 = mn.사원코드 
	where mn.사원코드 is not null
	  and a.재직구분 in ('001','100')  -- 위촉,재직자만
	  and a.사원코드 like @사원코드 +'%'
	  and a.사원명   like @사원명+'%'
	  and a.권한코드 like @권한코드+'%'
  else 
    select '0' CHK, a.사원코드, a.사원명, a.직급명_new as 직급, a.권한명, a.재직구분명,a.입사일자, a.소속조직명, '' 권한부여자, '' 권한부여일, 메뉴코드
	  from 사원마스터v a
      inner join  F_ORG_TopDown(@점포코드) OG on a.직상점포코드 = OG.점포코드     
      left outer join  #tmp_메뉴 mn on a.사원코드 = mn.사원코드 
	where mn.사원코드 is null
	  and a.재직구분 in ('001','100')
	   and a.사원코드 like @사원코드 +'%'
	  and a.사원명   like @사원명+'%'
	  and a.권한코드 like @권한코드+'%'


/*	
  -- 사원개별메뉴에 메뉴제외로 처리된건, 그룹권한에 있더라도 사용자메뉴가져올때 제외한다.///////////////////////
	  delete from #tmp_메뉴 
		where CD_PROGRAM in ( select CD_PROGRAM from #tmp_메뉴 where YN_MNU ='1' and cd_programgbn <> 'F')

 
  -- 메뉴 상위폴더 메뉴 체크된거, 하위메뉴 모두삭제
 	   select ROW_NUMBER() OVER( ORDER BY CD_PROGRAM DESC) AS NUM, CD_PROGRAM
 	     into #tmp_폴더메뉴  -- drop table  #tmp_폴더메뉴
	    from #tmp_메뉴 where YN_MNU ='1' and cd_programgbn = 'F'
   
	   declare @메뉴코드 varchar(15)='', @CNT int=0
	   while (select count(*) from #tmp_폴더메뉴 ) > 0 begin
			set @메뉴코드 =''
			set @CNT = 0
			select @cnt = count(*) from #tmp_폴더메뉴
			select @메뉴코드 =CD_PROGRAM from #tmp_폴더메뉴 where NUM=@cnt

		   delete from #tmp_메뉴 
			 where CD_PROGRAM in ( select CD_PROGRAM from  dbo.F_MENU_TopDown(@메뉴코드) )

			delete #tmp_폴더메뉴 where num=@cnt
	   end
   --///////////////////////////////////////////////////////////////////////////////////////////////////////////// 
   */
    