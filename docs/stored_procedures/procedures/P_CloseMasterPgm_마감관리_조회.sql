-- =============================================
-- Author:		S.H.J
-- Create date: 2016.09.29
-- Description:	마감관리 조회

-- S.H.J 2016.11.08	인사관리마감 추가

-- EXEC P_CloseMasterPgm_마감관리_조회 'tabpage4', '0000000001' ,'201701' ,'201702',null
-- EXEC P_CloseMasterPgm_마감관리_조회 'insaClose', null ,'201609' ,null,''
-- =============================================
CREATE PROCEDURE [dbo].[P_CloseMasterPgm_마감관리_조회]
  @TAB_ID		AS NVARCHAR(20)
, @점포코드		AS NVARCHAR(10)
, @시작날짜		AS NVARCHAR(6)
, @종료날짜		AS NVARCHAR(6)
, @구분			AS NVARCHAR(10) -- S.H.J 2016.11.08 인사관리 구분값

 
AS
BEGIN
	 
	SET NOCOUNT ON;
	
	/************************************************************************************************************************************************************************************
	 tabpage1. FP수수료 계좌이체신청 마감
	*************************************************************************************************************************************************************************************/
	 set @구분 = isnull(@구분,'')

	IF @TAB_ID = 'tabpage1'
	BEGIN
	  

	/*
		SELECT	WH.ACCYYMM
		,		WH.CD_BRANCH		AS CD_DEPT
		,		CD.단축본부명		AS 본부
		,		CD.지사명			AS 지사
		,		CD.점포명			AS 지점

		,		WH.YN_CLOSE

		,		WH.NO_REGIST												AS 등록자코드
		,		H1.사원명													AS 등록자
		,		CONVERT(NVARCHAR(22), DATEADD(d, 0, WH.DT_REGIST), 120)		AS 등록일자

		,		WH.NO_MODIFY												AS 수정자코드
		,		H2.사원명													AS 수정자
		,		CONVERT(NVARCHAR(22), DATEADD(d, 0, WH.DT_MODIFY), 120)		AS 수정일자
		FROM	FI_TRANSFER_CLOSE				WH
				LEFT OUTER JOIN 사원마스터		H1	ON	WH.NO_REGIST = H1.사원코드
				LEFT OUTER JOIN 사원마스터		H2	ON	WH.NO_MODIFY = H2.사원코드
				INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@시작날짜) CD ON WH.CD_BRANCH = CD.점포코드
			 
		WHERE	WH.ACCYYMM = @시작날짜
	 
		ORDER BY CD.순서3
		*/
		 
		select a.업적월 ACCYYMM, b.본부명 본부, b.지사명 지사, 
		       a.점포코드 as CD_DEPT,
			   a.파트마감,
			   isnull(a.지사마감,'N') 지사마감,
			   CONVERT(NVARCHAR(22), DATEADD(d, 0, (a.지사마감수정일자)), 120) 지사마감수정일자,
			   isnull(a.본사마감,'N') 본사마감,
			   CONVERT(NVARCHAR(22), DATEADD(d, 0, (a.본사마감수정일자)), 120) 본사마감수정일자,
			   isnull(a.송금마감,'N') as YN_CLOSE ,
			   a.송금마감등록자 등록자코드,
			  -- a.송금마감등록일자 등록일자,
			   CONVERT(NVARCHAR(22), DATEADD(d, 0, (a.송금마감등록일자)), 120) 등록일자,
			   h1.사원명 as 등록자,
			   a.송금마감수정자 수정자코드,
			  -- a.송금마감수정일자 수정일자,
			   CONVERT(NVARCHAR(22), DATEADD(d, 0, (a.송금마감수정일자)), 120) 수정일자,
			   h2.사원명 as 수정자
		  from 수수료마감  a(nolock)
		  inner join 점포마스터v b(nolock) on a.점포코드 = b.점포코드 --and b.본부 not in ('0000000008')
		  left outer join 사원마스터 h1(nolock) on a.송금마감등록자 = h1.사원코드
		  left outer join 사원마스터 h2(nolock) on a.송금마감수정자 = h2.사원코드 
		  INNER JOIN F_ORG_TopDown(@점포코드) CD ON a.점포코드 = CD.점포코드
		where 업적월 = @시작날짜
		  and isnull(송금마감,'') like @구분+'%'
		 order by a.본사마감 desc,a.본사마감수정일자,b.본부명,b.지사명
		 
	END
	 

	/************************************************************************************************************************************************************************************
	 tabpage2. FP원천징수신고마감
	*************************************************************************************************************************************************************************************/
	ELSE IF @TAB_ID = 'tabpage2'
	BEGIN

	    select a.업적월 ACCYYMM, b.본부명 본부, b.지사명 지사, 
		       a.점포코드 as CD_DEPT,
			   isnull(a.지사마감,'N') 지사마감,
			   CONVERT(NVARCHAR(22), DATEADD(d, 0, (a.지사마감수정일자)), 120) 지사마감수정일자,
			   isnull(a.본사마감,'N') 본사마감,
			   CONVERT(NVARCHAR(22), DATEADD(d, 0, (a.본사마감수정일자)), 120) 본사마감수정일자,
			   isnull(a.송금마감,'N') as 송금마감 ,
			   a.송금마감등록자 등록자코드,
			  -- a.송금마감등록일자 등록일자,
			   CONVERT(NVARCHAR(22), DATEADD(d, 0, (a.송금마감등록일자)), 120) 등록일자,
			   h1.사원명 as 등록자,
			   a.송금마감수정자 수정자코드,
			   CONVERT(NVARCHAR(22), DATEADD(d, 0, (a.송금마감수정일자)), 120) 송금마감수정일자,
			  -- 사업소득마감 조회
			  isnull(a.사업소득마감,'N') YN_CLOSE,
			   CONVERT(NVARCHAR(22), DATEADD(d, 0, (a.사업소득마감수정일자)), 120) 사업소득마감수정일자,
			   h3.사원명 as 사업소득마감수정자
		 from 수수료마감  a(nolock)
		  inner join 점포마스터v b(nolock) on a.점포코드 = b.점포코드  
		  left outer join 사원마스터 h1(nolock) on a.송금마감등록자 = h1.사원코드
		  left outer join 사원마스터 h2(nolock) on a.송금마감수정자 = h2.사원코드 
		  left outer join 사원마스터 h3(nolock) on a.사업소득마감수정자 = h3.사원코드 
		  INNER JOIN F_ORG_TopDown(@점포코드) CD ON a.점포코드 = CD.점포코드
		where 업적월 = @시작날짜
		  and isnull(사업소득마감,'N') like @구분+'%'
		 order by a.본사마감 desc,a.본사마감수정일자,b.본부명,b.지사명

	/*
		SELECT	WH.ACCYYMM
		,		WH.CD_BRANCH		AS CD_DEPT
		,		CD.단축본부명		AS 본부
		,		CD.지사명			AS 지사
		,		CD.점포명			AS 지점

		,		WH.YN_CLOSE

		,		WH.NO_REGIST												AS 등록자코드
		,		H1.사원명													AS 등록자
		,		CONVERT(NVARCHAR(22), DATEADD(d, 0, WH.DT_REGIST), 120)		AS 등록일자

		,		WH.NO_MODIFY												AS 수정자코드
		,		H2.사원명													AS 수정자
		,		CONVERT(NVARCHAR(22), DATEADD(d, 0, WH.DT_MODIFY), 120)		AS 수정일자
		FROM	FI_WITHHOLDING_CLOSE			WH
				LEFT OUTER JOIN 사원마스터		H1	ON	WH.NO_REGIST = H1.사원코드
				LEFT OUTER JOIN 사원마스터		H2	ON	WH.NO_MODIFY = H2.사원코드
				INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@시작날짜) CD ON WH.CD_BRANCH = CD.점포코드
				
			 
		WHERE	WH.ACCYYMM = @시작날짜
	 
		
		ORDER BY CD.순서3
		*/
	END

	/************************************************************************************************************************************************************************************
	 tabpage3. 원천징수환급금 신청 마감
	*************************************************************************************************************************************************************************************/

	ELSE IF @TAB_ID = 'tabpage3'
	BEGIN
 
		SELECT	RT.ACCYYYY			AS ACCYYMM
		,		CD.본부명_단축		AS 본부
		,		CD.지사명			AS 지사
		,		RT.CD_BRANCH		AS CD_DEPT
		,		CD.점포명			AS 지점

		,		RT.YN_CLOSE

		,		RT.NO_REGIST												AS 등록자코드
		,		H1.사원명													AS 등록자
		,		CONVERT(NVARCHAR(22), DATEADD(d, 0, RT.DT_REGIST), 120)		AS 등록일자

		,		RT.NO_MODIFY												AS 수정자코드
		,		H2.사원명													AS 수정자
		,		CONVERT(NVARCHAR(22), DATEADD(d, 0, RT.DT_MODIFY), 120)		AS 수정일자

		FROM	FI_RETURNTAX_CLOSE				RT
				LEFT OUTER JOIN 사원마스터		H1	ON	RT.NO_REGIST = H1.사원코드
				LEFT OUTER JOIN 사원마스터		H2	ON	RT.NO_MODIFY = H2.사원코드

				INNER JOIN F_ORG_TopDown(@점포코드) CD ON RT.CD_BRANCH = CD.점포코드
				
		WHERE	RT.ACCYYYY = @시작날짜

		ORDER BY CD.순서3
	END

	/************************************************************************************************************************************************************************************
	 tabpage4. FP원천징수용신고현황마감
	*************************************************************************************************************************************************************************************/
	ELSE IF @TAB_ID = 'tabpage4'
	BEGIN

		SELECT	WH.ACCYYMM
		,		WH.CLOSE_YN													AS YN_CLOSE

		,		WH.NO_REGIST												AS 등록자코드
		,		H1.사원명													AS 등록자
		,		CONVERT(NVARCHAR(22), DATEADD(d, 0, WH.DT_REGIST), 120)		AS 등록일자

		,		WH.NO_MODIFY												AS 수정자코드
		,		H2.사원명													AS 수정자
		,		CONVERT(NVARCHAR(22), DATEADD(d, 0, WH.DT_MODIFY), 120)		AS 수정일자
		
		FROM	IS_MONTH_CLOSED					WH

				LEFT OUTER JOIN 사원마스터		H1	ON	WH.NO_REGIST = H1.사원코드
				LEFT OUTER JOIN 사원마스터		H2	ON	WH.NO_MODIFY = H2.사원코드
				
		WHERE	WH.ACCYYMM BETWEEN @시작날짜 AND @종료날짜

		ORDER BY WH.ACCYYMM
	END
	ELSE IF @TAB_ID = 'tabpage4_magam'  -- 마감체크...
	BEGIN
    
	
		select case when YN_CLOSE = 'T' then 'T' else 'F' end as 마감여부
		  from (
			SELECT	max(WH.CLOSE_YN)	AS YN_CLOSE 
			FROM	IS_MONTH_CLOSED					WH 
			WHERE	WH.ACCYYMM BETWEEN  @시작날짜 AND @종료날짜
			  and   CLOSE_YN = 'T'
		  ) AA 
	 
	  
	END
	/************************************************************************************************************************************************************************************
	 tabpage5. 사업계획등록마감
	*************************************************************************************************************************************************************************************/
	ELSE IF @TAB_ID = 'BUSINESS'
	BEGIN
		SELECT	BP.BIZ_YYYY			AS ACCYYMM
		,		CD.본부명_단축		AS 본부
		,		CD.지사명			AS 지사
		,		BP.CD_DIVISION		AS CD_DEPT

		,		BP.YN_CLOSE

		,		BP.NO_REGIST												AS 등록자코드
		,		H1.사원명													AS 등록자
		,		CONVERT(NVARCHAR(22), DATEADD(d, 0, BP.DT_REGIST), 120)		AS 등록일자

		,		BP.NO_MODIFY												AS 수정자코드
		,		H2.사원명													AS 수정자
		,		CONVERT(NVARCHAR(22), DATEADD(d, 0, BP.DT_MODIFY), 120)		AS 수정일자
		FROM	DV_BUSINESS_PLAN_CLOSE			BP
				LEFT OUTER JOIN 사원마스터		H1	ON	BP.NO_REGIST = H1.사원코드
				LEFT OUTER JOIN 사원마스터		H2	ON	BP.NO_MODIFY = H2.사원코드
				INNER JOIN F_ORG_TopDown(@점포코드) CD ON BP.CD_DIVISION = CD.점포코드	 
				
		WHERE	BP.BIZ_YYYY = @시작날짜
		
		ORDER BY CD.순서3
	END

	/************************************************************************************************************************************************************************************
	 tabpage6. 본사종합분석 마감
	*************************************************************************************************************************************************************************************/

	ELSE IF @TAB_ID = 'tabpage6'
	BEGIN
		SELECT	SA.ACCYYMM
		,		CD.단축본부명			AS 본부
		,		CD.지사명			AS 지사
		,		SA.CD_BRANCH		AS CD_DEPT
		,		CD.점포명			AS 지점

		,		SA.YN_CLOSE

		,		SA.NO_REGIST												AS 등록자코드
		,		H1.사원명													AS 등록자
		,		CONVERT(NVARCHAR(22), DATEADD(d, 0, SA.DT_REGIST), 120)		AS 등록일자

		,		SA.NO_MODIFY												AS 수정자코드
		,		H2.사원명													AS 수정자
		,		CONVERT(NVARCHAR(22), DATEADD(d, 0, SA.DT_MODIFY), 120)		AS 수정일자

		FROM	FS_SYNTHESIZE_ANALYSIS_CLOSE	SA
				LEFT OUTER JOIN 사원마스터		H1	ON	SA.NO_REGIST = H1.사원코드
				LEFT OUTER JOIN 사원마스터		H2	ON	SA.NO_MODIFY = H2.사원코드

				INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@시작날짜) CD ON SA.CD_BRANCH = CD.점포코드
				
		WHERE	SA.ACCYYMM = @시작날짜
		 
		
		ORDER BY CD.순서3
	END

	/************************************************************************************************************************************************************************************
	 tabpage7. 분할지급자료생성마감 마감
	*************************************************************************************************************************************************************************************/

	ELSE IF @TAB_ID = 'tabpage7'
	BEGIN
		--
		SELECT	DC.PAY_YYMM	AS ACCYYMM
		,		DC.CLOSE_YN AS YN_CLOSE

		,		DC.NO_REGIST												AS 등록자코드
		,		H1.사원명													AS 등록자
		,		CONVERT(NVARCHAR(22), DATEADD(d, 0, DC.DT_REGIST), 120)		AS 등록일자

		,		DC.NO_MODIFY												AS 수정자코드
		,		H2.사원명													AS 수정자
		,		CONVERT(NVARCHAR(22), DATEADD(d, 0, DC.DT_MODIFY), 120)		AS 수정일자
		
		FROM	BR_DIVIEDPAY_CLOSE				DC
				LEFT OUTER JOIN 사원마스터		H1	ON	DC.NO_REGIST = H1.사원코드
				LEFT OUTER JOIN 사원마스터		H2	ON	DC.NO_MODIFY = H2.사원코드
				
		WHERE	DC.PAY_YYMM BETWEEN @시작날짜 AND @종료날짜
		ORDER BY DC.PAY_YYMM
	END

	/************************************************************************************************************************************************************************************
	 tabpage8. 내근직급여마감
	*************************************************************************************************************************************************************************************/

	ELSE IF @TAB_ID = 'tabpage8'
	BEGIN
		SELECT	DC.PAY_YYMM			AS ACCYYMM
		,		DC.CLOSE_YN			AS YN_CLOSE

		,		DC.NO_REGIST												AS 등록자코드
		,		H1.사원명													AS 등록자
		,		CONVERT(NVARCHAR(22), DATEADD(d, 0, DC.DT_REGIST), 120)		AS 등록일자

		,		DC.NO_MODIFY												AS 수정자코드
		,		H2.사원명													AS 수정자
		,		CONVERT(NVARCHAR(22), DATEADD(d, 0, DC.DT_MODIFY), 120)		AS 수정일자
		
		FROM	FI_EMPLOYEE_SALARY_CLOSE		DC
				LEFT OUTER JOIN 사원마스터		H1	ON	DC.NO_REGIST = H1.사원코드
				LEFT OUTER JOIN 사원마스터		H2	ON	DC.NO_MODIFY = H2.사원코드
				
		WHERE	DC.PAY_YYMM BETWEEN @시작날짜 AND @종료날짜
		ORDER BY DC.PAY_YYMM
	END 

	/************************************************************************************************************************************************************************************
	 insaClose. 인사관리 마감	2016.11.08 추가
	*************************************************************************************************************************************************************************************/

	ELSE IF @TAB_ID = 'insaClose_old'
	BEGIN
		SELECT	A.업적년월			AS ACCYYMM			
		,		A.구분				AS GBN
		,		A.마감적용일자		AS DATE_S
		,		A.마감여부			AS YN_CLOSE	 
		,		A.등록사원코드		AS 등록자코드
		,		H1.사원명			AS 등록자
		,		A.등록일자			AS 등록일자
	 
		FROM	SY_마감관리			A	 
				LEFT OUTER JOIN 사원마스터		H1	ON	A.등록사원코드 = H1.사원코드
				 
		WHERE	구분 LIKE @구분 + '%'
		AND		업적년월 = @시작날짜 
		
		ORDER BY 업적년월 ASC
 
	END

	/************************************************************************************************************************************************************************************
	 insaClose. 인사관리 마감	2016.11.08 추가
	*************************************************************************************************************************************************************************************/

	ELSE IF @TAB_ID = 'insaClose'
	BEGIN
		  
        
       select a.입사신청서, a.조직이동, a.비고, a.등록사원코드, a.등록일자, a.수정사원코드,
	           CONVERT(NVARCHAR(22), DATEADD(d, 0, (a.수정일자)), 120) 수정일자 ,
	          b.사원명 등록사원명, c.사원명 수정사원명
	     from 마감마스터_인사 a
	    left outer join 사원마스터 b on a.등록사원코드 = b.사원코드 
		left outer join 사원마스터 c on a.수정사원코드 = c.사원코드 


	END


END

