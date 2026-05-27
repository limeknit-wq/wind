
  /*
  DESC : 인별 마감 순위...
  IC,Kim  2019.04.17
  */

-- P_NewContractSalesHumanRating_인별순위조회 '201901','201903','1','','L','0000000001'   
CREATE proc [dbo].[P_NewContractSalesHumanRating_인별순위조회]
 @시작년월    varchar(6)='',
 @종료년월    varchar(6)='',
 @순위조건    varchar(10)='',  -- 1: MC , 2: 월납, 3 : 건수
 @직책코드    varchar(10)='',
 @생손보      varchar(10)='',   -- L : 생보, N : 손보
 @점포코드    varchar(10)=''
 as
  set nocount on;
   
    
   declare @시작년월_전월 varchar(6) = ''
          ,@종료년월_전월 varchar(6) = ''

 --회차년월 생성
 -----------------------------------------------//시작
 CREATE TABLE #회차년월 (산출년월 VARCHAR(6))

 DECLARE  @i INT = 1
         ,@체크년월 VARCHAR(6) = ''

 SET @체크년월 = @시작년월;
 

 WHILE @체크년월 <= @종료년월
 BEGIN
      IF @체크년월 = @종료년월
	  BEGIN
	      INSERT #회차년월(산출년월) VALUES (@체크년월);
	  END
	  ELSE
	  BEGIN
	      INSERT #회차년월(산출년월) VALUES (@체크년월);
	  END

	  SELECT @체크년월 = CONVERT(VARCHAR(6),DATEADD(M,1,@체크년월+'01'),112);
 END
 -----------------------------------------------//끝
    
 create table #tmp_업적현황_마스터( 
  사원코드        varchar(10) not null,
  사원명          varchar(50) null,
  직상점포코드    varchar(10) null,
  재적대상여부    varchar(1) null,
  가동재적여부    varchar(1) null,
  업적대상여부    varchar(1) null
  ) 

  -- 집계대상자만 가지고 작업
  insert into #tmp_업적현황_마스터( 사원코드, 사원명, 직상점포코드,재적대상여부, 가동재적여부, 업적대상여부 ) 
  select  사원코드, 사원명, 직상점포코드, 재적대상여부, 가동재적여부, 업적대상여부 
	from dbo.F_재적기준(@점포코드,@종료년월) a
   where 집계대상 ='Y' 

      --집계된 자료 임시저장
	  select a.산출년월
	         ,MA.사원코드 
	         ,sum(a.계약건수) AS 건수
			 ,sum(case when a.보험사코드 =  'ISR112' then MC  else 0 end) as MC
			 ,sum(case when a.보험사코드 =  'ISR112' then NMC else 0 end) as NMC
			 ,sum(case when (a.보험사코드 <> 'ISR112' and c.STR_RELATION2 = 'L') then MC  else 0 end) as 신인C  -- 타생손보.
			 ,sum(case when (a.보험사코드 <> 'ISR112' and c.STR_RELATION2 = 'L') then NMC else 0 end) as 신인NC
			 ,sum(a.월납P)    AS 월납
			 ,sum(a.비월납)   AS 비월납
			 ,sum(a.일시납)   AS 일시납
			 ,sum(a.환수성적) AS 환수성적
			 ,SPACE(10)       AS 직책코드
	   into #tmp_인별마감순위
	   from #tmp_업적현황_마스터 MA
	        LEFT OUTER JOIN 계약_랭킹성적재마감 a (nolock) ON MA.사원코드 = a.사원코드 
	        inner join sy_hrcode c (nolock) on a.보험사코드 = c.CD_CODE and c.cl_code = 'IS01'  and c.STR_RELATION2 like @생손보+'%' -- 'L' -- 생보만.  --and c.yn_use = 'T' -- 
	   where  a.산출년월 between  @시작년월  and @종료년월
	  group by a.산출년월,MA.사원코드 
   
   --실적없는 인원 체크
   ----------------------------------------------------------------------------//시작
   INSERT #tmp_인별마감순위(산출년월,사원코드,건수,MC,NMC,신인C,신인NC,월납,비월납,일시납,환수성적)
   SELECT B.산출년월 AS 산출년월
         ,A.사원코드
         ,0 AS 건수
		 ,0 AS MC
		 ,0 AS NMC
		 ,0 AS 신인C
		 ,0 AS 신인NC
		 ,0 AS 월납
		 ,0 AS 비월납
		 ,0 AS 일시납
		 ,0 AS 환수성적
     FROM #tmp_업적현황_마스터 A
	      INNER JOIN #회차년월 B ON B.산출년월 <= @종료년월
	 WHERE NOT EXISTS (SELECT 'X' FROM #tmp_인별마감순위 WHERE 사원코드 = A.사원코드)
   ----------------------------------------------------------------------------//끝


   --2.위촉사원의 직책 설정
   ----------------------------------------------------------------------------//시작
   --1.직책코드 설정
   UPDATE A
      SET A.직책코드 = ISNULL(B.직책코드,'')
     FROM #tmp_인별마감순위 A
	      INNER JOIN 사원점포변경이력 B (NOLOCK) ON A.사원코드 = B.사원코드
		                                       AND (A.산출년월 BETWEEN LEFT(B.시작년월,6) AND LEFT(B.종료년월,6)) 
   ----------------------------------------------------------------------------//끝

   -- 1: MC , 2: 월납, 3 : 건수, 4:MC+신인C
   if (@순위조건 = '1' )
       select LEFT(a.산출년월,4) AS 산출년도, RIGHT(a.산출년월,2) AS 산출월, hu.본부명, hu.지점명, hu.팀명
	          ,E.권한명 AS 직책명_new, hu.사원명, dbo.UFN_GET_위촉차월수(a.사원코드, a.산출년월+'01') as 위촉차월수
	          ,a.*
			  ,(a.MC+a.신인C) AS MC신인C
	    from #tmp_인별마감순위 a
	         inner join 사원마스터v hu on a.사원코드 = hu.사원코드 
		     inner join F_ORG_TopDown(@점포코드) OG on hu.직상점포코드 = OG.점포코드
			 LEFT OUTER JOIN SY_권한관리 E (NOLOCK) ON A.직책코드 = E.권한코드
		where 직책코드_new like @직책코드+'%'
			 --and hu.본부 <> '0000000180'
		order by a.산출년월,a.MC desc, a.사원코드

	 if (@순위조건 = '2' )
       select LEFT(a.산출년월,4) AS 산출년도, RIGHT(a.산출년월,2) AS 산출월, hu.본부명, hu.지점명, hu.팀명
	          ,E.권한명 AS 직책명_new, hu.사원명, dbo.UFN_GET_위촉차월수(a.사원코드, a.산출년월+'01') as 위촉차월수
	          ,a.*
			  ,(a.MC+a.신인C) AS MC신인C
	     from #tmp_인별마감순위 a
	          inner join 사원마스터v hu on a.사원코드 = hu.사원코드 
		      inner join F_ORG_TopDown(@점포코드) OG on hu.직상점포코드 = OG.점포코드
			  LEFT OUTER JOIN SY_권한관리 E (NOLOCK) ON A.직책코드 = E.권한코드
		where 직책코드_new like @직책코드+'%'
		   --and hu.본부 <> '0000000180'
		order by a.산출년월,a.월납 desc, a.사원코드

	 if (@순위조건 = '3' )
       select LEFT(a.산출년월,4) AS 산출년도, RIGHT(a.산출년월,2) AS 산출월, hu.본부명, hu.지점명, hu.팀명
	          ,E.권한명 AS 직책명_new, hu.사원명, dbo.UFN_GET_위촉차월수(a.사원코드, a.산출년월+'01') as 위촉차월수
	          ,a.*
			  ,(a.MC+a.신인C) AS MC신인C
	    from #tmp_인별마감순위 a
	         inner join 사원마스터v hu on a.사원코드 = hu.사원코드 
		     inner join F_ORG_TopDown(@점포코드) OG on hu.직상점포코드 = OG.점포코드
			 LEFT OUTER JOIN SY_권한관리 E (NOLOCK) ON A.직책코드 = E.권한코드
		where 직책코드_new like @직책코드+'%'
		   --and hu.본부 <> '0000000180'
		order by a.산출년월,a.건수 desc, a.사원코드

   -- 1: MC , 2: 월납, 3 : 건수, 4:MC+신인C
   if (@순위조건 = '4' )
       select LEFT(a.산출년월,4) AS 산출년도, RIGHT(a.산출년월,2) AS 산출월, hu.본부명, hu.지점명, hu.팀명
	          ,E.권한명 AS 직책명_new, hu.사원명, dbo.UFN_GET_위촉차월수(a.사원코드, a.산출년월+'01') as 위촉차월수
	          ,a.*
			  ,(a.MC+a.신인C) AS MC신인C
	    from #tmp_인별마감순위 a
	         inner join 사원마스터v hu on a.사원코드 = hu.사원코드 
		     inner join F_ORG_TopDown(@점포코드) OG on hu.직상점포코드 = OG.점포코드
			 LEFT OUTER JOIN SY_권한관리 E (NOLOCK) ON A.직책코드 = E.권한코드
		where 직책코드_new like @직책코드+'%'
			 --and hu.본부 <> '0000000180'
		order by a.산출년월, (a.MC+a.신인C) desc, a.사원코드

    drop table #회차년월;