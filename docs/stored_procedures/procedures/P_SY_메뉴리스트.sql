
 -- P_sy_메뉴리스트 'admin'
-- drop proc P_sy_메뉴리스트
CREATE proc [dbo].[P_SY_메뉴리스트]
 @사원코드  nvarchar(10) = ''
as
  set nocount on

  declare
    @조직권한코드 varchar(2)
    ,@사업단      varchar(15)

  -- 권한체크  00 전체권한이면, 게시판 모두 가져오기...
  -- select @조직권한코드 = 조직권한코드 from 사원마스터v where 사원코드 = 'admin'

  select @사업단 = 사업단
  from  사원마스터v (nolock)
  where 사원코드 = @사원코드

  -- drop table #tmp_메뉴
  select * into #tmp_메뉴 from (

    -- 사용자에 체크된 메뉴가져오기
    select A.NO_EMP,B.CD_PROGRAM,A.CD_AUTHORITY,isnull(C.YN_MNU,'0') YN_MNU ,B.CD_PROGRAMGBN
	  from SY_SYSUSER A(nolock)
	        INNER JOIN SY_USER_MNU C(nolock) ON A.NO_EMP = C.NO_EMP
			INNER JOIN SY_MENU_MST B(nolock) ON C.CD_PROGRAM = B.CD_PROGRAM  and B.YN_USE = '1'			
	where A.NO_EMP = @사원코드
	  and A.CD_AUTHORITY not in ('00091' )  -- 입사예정자(후보자) 개인메뉴제외.

    union
    -- 2021-08-25, 추가 메가에프만 해당, 후보자도 적용되게끔 요청
    select A.NO_EMP,B.CD_PROGRAM,A.CD_AUTHORITY,isnull(C.YN_MNU,'0') YN_MNU ,B.CD_PROGRAMGBN
	  from SY_SYSUSER A(nolock)
	        INNER JOIN SY_USER_MNU C(nolock) ON A.NO_EMP = C.NO_EMP
			INNER JOIN SY_MENU_MST B(nolock) ON C.CD_PROGRAM = B.CD_PROGRAM  and B.YN_USE = '1'			
	where A.NO_EMP = @사원코드
	  and A.CD_AUTHORITY = '00091'  -- 입사예정자(후보자)
      and @사업단 = '0000004683' -- 메가에프 사업단

	union 
	-- 그룹메뉴권한체크..
	select A.NO_EMP,B.CD_PROGRAM,A.CD_AUTHORITY,'0' YN_MNU,B.CD_PROGRAMGBN
	 from SY_SYSUSER A(nolock)
	    INNER JOIN SY_GROUP_MNU C(nolock) ON A.CD_AUTHORITY = C.CD_AUTHORITY
		INNER JOIN SY_MENU_MST B(nolock) ON C.CD_PROGRAM = B.CD_PROGRAM  and B.YN_USE = '1' and C.CD_PROGRAM not like 'MN0202%' -- 사업단 게시판 제외
	where A.NO_EMP =  @사원코드 
	 
	union
	-- 사업단게시판 가져오기.1  ---------------------------------- 최상위명칭만
	select A.NO_EMP,B.CD_PROGRAM,A.CD_AUTHORITY,'0' YN_MNU,B.CD_PROGRAMGBN
	 from SY_SYSUSER A(nolock)
	    INNER JOIN SY_GROUP_MNU C(nolock) ON A.CD_AUTHORITY = C.CD_AUTHORITY
		INNER JOIN SY_MENU_MST B(nolock) ON C.CD_PROGRAM = B.CD_PROGRAM  and B.YN_USE = '1' and C.CD_PROGRAM = 'MN0202' -- 사업단 게시판 최상위 명 가져오기..  
      where A.NO_EMP =  @사원코드
   
    -- 사업단게시판 가져오기 2 ---------------------------------- 해당사업단게시판만.. but 전체권한자는 전체가져와야함.
    UNION
	select A.NO_EMP,B.CD_PROGRAM,A.CD_AUTHORITY,'0' YN_MNU,B.CD_PROGRAMGBN
	 from SY_SYSUSER A(nolock)
	    INNER JOIN SY_GROUP_MNU C(nolock) ON A.CD_AUTHORITY = C.CD_AUTHORITY
		INNER JOIN SY_MENU_MST B(nolock) ON C.CD_PROGRAM = B.CD_PROGRAM  and B.YN_USE = '1' and C.CD_PROGRAM like  'MN0202%'  -- 사업단 게시판만 별도로 가져오기.  
		inner join 사원마스터v hu(nolock) on hu.사원코드 = A.NO_EMP 
		      and ( case when A.CD_ORG_AUTHORITY = '00' then 1 else hu.사업단  end   -- 전체권한자는 모두 보이게
			     =  case when A.CD_ORG_AUTHORITY= '00' then 1 else B.BTN_NAM_20 end ) --  소속조직의: 해당사업단게시판 만...
	where A.NO_EMP =  @사원코드 
	 
 ) A
  
   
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


  -- sys메뉴에서 저장버튼 = 1 then 사용자.저장버튼=1 then 1 else 그룹.저장버튼 end
  SELECT * FROM (
  select A.NO_EMP,A.CD_PROGRAM,B.NM_PROGRAM,B.CD_PARENT,B.NO_LEVEL,B.CD_PROGRAMGBN,D.YN_USE,B.URL,B.BOARD_ID,

           case when B.BTN_SAVE  = '1' then -- 시스템메뉴 = '1'
		                                CASE WHEN D.BTN_SAVE = '1' THEN '1' ELSE isnull(C.BTN_SAVE,'0') END   -- 사용자메뉴 = 1 이면 1로, 1이아니면, 그룹거 사용
									   else '0' end BTN_SAVE,
		   case when B.BTN_NEW   = '1' then
		                                CASE WHEN D.BTN_NEW = '1' THEN '1' ELSE isnull(C.BTN_NEW,'0') END    
		                               else '0' end BTN_NEW,
		   case when B.BTN_DEL   = '1' then
		                                CASE WHEN D.BTN_DEL = '1' THEN '1' ELSE isnull(C.BTN_DEL,'0') END    
		                               else '0' end BTN_DEL,
		   case when B.BTN_VIEW  = '1' then 
		                                CASE WHEN D.BTN_VIEW = '1' THEN '1' ELSE isnull(C.BTN_VIEW,'0') END   
                                       else '0' end BTN_VIEW,
		   case when B.BTN_PRT   = '1' then 
		                                CASE WHEN D.BTN_PRT = '1' THEN '1' ELSE isnull(C.BTN_PRT,'0') END   
                                       else '0' end BTN_PRT,
		   case when B.BTN_EXCEL = '1' then
		                                CASE WHEN D.BTN_EXCEL = '1' THEN '1' ELSE isnull(C.BTN_EXCEL,'0') END    
		   		                       else '0' end BTN_EXCEL,
		                           
		   b.BTN_NAM_01,b.BTN_NAM_02,b.BTN_NAM_03,b.BTN_NAM_04,b.BTN_NAM_05,
		   b.BTN_NAM_06,b.BTN_NAM_07,b.BTN_NAM_08,b.BTN_NAM_09,b.BTN_NAM_10,
		   b.BTN_NAM_11,b.BTN_NAM_12,b.BTN_NAM_13,b.BTN_NAM_14,b.BTN_NAM_15,
		   b.BTN_NAM_16,b.BTN_NAM_17,b.BTN_NAM_18,b.BTN_NAM_19,b.BTN_NAM_20,

		   case when b.BTN_YN_01 = '1' then
		                                CASE WHEN D.BTN_YN_01='1' THEN '1' ELSE ISNULL(C.BTN_YN_01,'0') END
									   else '0' end BTN_YN_01,
		   case when b.BTN_YN_02 = '1' then
		                                CASE WHEN D.BTN_YN_02='1' THEN '1' ELSE ISNULL(C.BTN_YN_02,'0') END
		                               else '0' end BTN_YN_02,
		   case when b.BTN_YN_03 = '1' then 
		                                CASE WHEN D.BTN_YN_03='1' THEN '1' ELSE ISNULL(C.BTN_YN_03,'0') END
		                               else '0' end BTN_YN_03,
		   case when b.BTN_YN_04 = '1' then 
		                                CASE WHEN D.BTN_YN_04='1' THEN '1' ELSE ISNULL(C.BTN_YN_04,'0') END
		                               else '0' end BTN_YN_04,  
		   case when b.BTN_YN_05 = '1' then 
		                                CASE WHEN D.BTN_YN_05='1' THEN '1' ELSE ISNULL(C.BTN_YN_05,'0') END
		                               else '0' end BTN_YN_05,
		   case when b.BTN_YN_06 = '1' then 
		                                CASE WHEN D.BTN_YN_06='1' THEN '1' ELSE ISNULL(C.BTN_YN_06,'0') END
		                               else '0' end BTN_YN_06,
		   case when b.BTN_YN_07 = '1' then 
		                                CASE WHEN D.BTN_YN_07='1' THEN '1' ELSE ISNULL(C.BTN_YN_07,'0') END
		                               else '0' end BTN_YN_07,
           case when b.BTN_YN_08 = '1' then 
		                                CASE WHEN D.BTN_YN_08='1' THEN '1' ELSE ISNULL(C.BTN_YN_08,'0') END
		                               else '0' end BTN_YN_08,
		   case when b.BTN_YN_09 = '1' then 
		                                CASE WHEN D.BTN_YN_09='1' THEN '1' ELSE ISNULL(C.BTN_YN_09,'0') END
		                               else '0' end BTN_YN_09,
		   case when b.BTN_YN_10 = '1' then 
		                                CASE WHEN D.BTN_YN_10='1' THEN '1' ELSE ISNULL(C.BTN_YN_10,'0') END
		                               else '0' end BTN_YN_10,
		   case when b.BTN_YN_11 = '1' then 
		                                CASE WHEN D.BTN_YN_11='1' THEN '1' ELSE ISNULL(C.BTN_YN_11,'0') END
		                               else '0' end BTN_YN_11,
		   case when b.BTN_YN_12 = '1' then 
		                                CASE WHEN D.BTN_YN_12='1' THEN '1' ELSE ISNULL(C.BTN_YN_12,'0') END
		                               else '0' end BTN_YN_12,
		   case when b.BTN_YN_13 = '1' then 
		                                CASE WHEN D.BTN_YN_13='1' THEN '1' ELSE ISNULL(C.BTN_YN_13,'0') END
		                               else '0' end BTN_YN_13,
		   case when b.BTN_YN_14 = '1' then 
		                                CASE WHEN D.BTN_YN_14='1' THEN '1' ELSE ISNULL(C.BTN_YN_14,'0') END
		                               else '0' end BTN_YN_14,
		   case when b.BTN_YN_15 = '1' then 
		                                CASE WHEN D.BTN_YN_15='1' THEN '1' ELSE ISNULL(C.BTN_YN_15,'0') END
		                               else '0' end BTN_YN_15,
		   case when b.BTN_YN_16 = '1' then 
		                                CASE WHEN D.BTN_YN_16='1' THEN '1' ELSE ISNULL(C.BTN_YN_16,'0') END
		                               else '0' end BTN_YN_16,
		   case when b.BTN_YN_17 = '1' then 
		                                CASE WHEN D.BTN_YN_17='1' THEN '1' ELSE ISNULL(C.BTN_YN_17,'0') END
		                               else '0' end BTN_YN_17,
		   case when b.BTN_YN_18 = '1' then 
		                                CASE WHEN D.BTN_YN_18='1' THEN '1' ELSE ISNULL(C.BTN_YN_18,'0') END
		                               else '0' end BTN_YN_18,
		   case when b.BTN_YN_19 = '1' then 
		                                CASE WHEN D.BTN_YN_19='1' THEN '1' ELSE ISNULL(C.BTN_YN_19,'0') END
		                               else '0' end BTN_YN_19,
		   case when b.BTN_YN_20 = '1' then 
		                                CASE WHEN D.BTN_YN_20='1' THEN '1' ELSE ISNULL(C.BTN_YN_20,'0') END
		                               else '0' end BTN_YN_20,
		   B.NO_DISPLAY,B.MENU_IDX,
		   B.MENU_BOLD,
		   B.MENU_BOLD_COLOR 
    from #tmp_메뉴 A
     inner join SY_MENU_MST       B(nolock) on A.CD_PROGRAM = B.CD_PROGRAM
	 left outer join SY_GROUP_MNU C(nolock) ON A.CD_AUTHORITY = C.CD_AUTHORITY and A.CD_PROGRAM = C.CD_PROGRAM
	 left outer join SY_USER_MNU  D(nolock) ON A.NO_EMP = D.NO_EMP and A.CD_PROGRAM = D.CD_PROGRAM
 ) A
	  order by A.NO_DISPLAY asc 
	
