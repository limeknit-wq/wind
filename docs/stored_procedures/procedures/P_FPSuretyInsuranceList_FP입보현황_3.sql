


--	select *        FROM    DBO.[F_재적기준_사용인코드_전체기준]('20170118') a where 점포코드 ='0000000535'


-- =============================================
-- Author:		S.H.J
-- Create date: 2016.09.19
-- Description:	FP입보현황

-- 2016.10.06  S.H.J 입사년차 추가  신은미 주임 요청.. 
-- 2016.10.31 S.H.J 연령대 추가 신은미 주임 요청.. 
-- 2016.12.22 S.H.J 위촉차월 추가 신은미 주임 요청.. 
-- EXEC P_FPSuretyInsuranceList_FP입보현황 '0000000159','201710','A','F'
-- EXEC P_FPSuretyInsuranceList_FP입보현황_3 '0000000100','201710','A','F'


-- =============================================
CREATE PROCEDURE [dbo].[P_FPSuretyInsuranceList_FP입보현황_3]
@점포코드		AS VARCHAR(10)
, @조회년월		AS VARCHAR(6)
, @구분값		AS VARCHAR(1) -- A:전체, B:5년차 이상
, @재직구분     as varchar(1) = ''  -- T: 퇴직, F:재직

AS
DECLARE @조회일자		AS	VARCHAR(8)		 
,		@시작년차		AS	VARCHAR(10)
,		@종료년차		AS	VARCHAR(10)
,		@업적년월		AS  VARCHAR(10)
,		@업적년월_입보	AS  VARCHAR(10)
,		@P1_MON			AS  NVARCHAR(6)
,       @P2_MON			AS  NVARCHAR(6)
,       @P3_MON			AS  NVARCHAR(6)
,       @P24_MON		AS  NVARCHAR(6)
,       @P38_MON		AS  NVARCHAR(6)
BEGIN
	 
	SET NOCOUNT ON;
	SET ANSI_WARNINGS OFF; -- '경고: 집계 또는 다른 SET 작업에 의해 Null 값이 제거되었습니다.' 처리

    set @재직구분 = isnull(@재직구분,'')
	set @재직구분 = 'F'


	set @조회일자 = @조회년월 + '31' --말일로 셋팅
	SET @업적년월 = CONVERT(NVARCHAR(6), DATEADD(MM, -1, CONVERT(DATETIME, @조회년월 + '01')), 112)

	/************************************************************************************************************************************************************************************
	  0.집계성 테이블
	*************************************************************************************************************************************************************************************/
	create table #TAMP_FP입보현황(  

		점포코드					varchar(10)
		, 본부						varchar(10)
		, 본부명					varchar(50)
		, 지사						varchar(10)
		, 지사명					varchar(50)
		, 지점						varchar(10)
		, 지점명					varchar(50)
		, 팀						varchar(10)
		, 팀명						varchar(50)
		, 직상점포코드              varchar(10)

		, 사원코드					varchar(10)
		, 사원명					varchar(50)
		, 연령대					varchar(10)
		, 입사년차					varchar(10)
		, 위촉차월					varchar(10)		 
	
		, 영업유무					varchar(10)
		, 재적						int				default 0
		, 특별위촉재적				int				default 0
	
		, 보증보험					int				default 0
		, 보증보험_금액				numeric(18, 0)	default 0
		, 어음공증					int				default 0
		, 어음공증_금액				numeric(18, 0)	default 0
		, 근저당설정				int				default 0
		, 근저당설정_금액			numeric(18, 0)	default 0
		, 질권설정					int				default 0
		, 질권설정_금액				numeric(18, 0)	default 0
		, 현금예치					int				default 0
		, 현금예치_금액				numeric(18, 0)	default 0
		, 기타						int				default 0
		, 기타_금액					numeric(18, 0)	default 0
		, FP입보현황계				int				default 0
		, FP입보현황계_금액			numeric(18, 0)	default 0
		, 미입보					int				default 0
		, 입보율					numeric(18, 2)	default 0.00
	
		, 순서						numeric(18, 0)	default 0
		, 레벨						int				default 0
		)
	
	create table #TAMP_회사계(  

		점포코드					varchar(10)
		, 본부						varchar(10)
		, 본부명					varchar(50)
		, 지사						varchar(10)
		, 지사명					varchar(50)
		, 지점						varchar(10)
		, 지점명					varchar(50)
		, 팀						varchar(10)
		, 팀명						varchar(50)
		, 직상점포코드              varchar(10)

		, 사원코드					varchar(10)
		, 사원명					varchar(50)
		, 연령대					varchar(10)
		, 입사년차					varchar(10)
		, 위촉차월					varchar(10)	

		, 영업유무					varchar(10)
		, 재적						int				default 0
		, 특별위촉재적				int				default 0
	
		, 보증보험					int				default 0
		, 보증보험_금액				numeric(18, 0)	default 0
		, 어음공증					int				default 0
		, 어음공증_금액				numeric(18, 0)	default 0
		, 근저당설정				int				default 0
		, 근저당설정_금액			numeric(18, 0)	default 0
		, 질권설정					int				default 0
		, 질권설정_금액				numeric(18, 0)	default 0
		, 현금예치					int				default 0
		, 현금예치_금액				numeric(18, 0)	default 0
		, 기타						int				default 0
		, 기타_금액					numeric(18, 0)	default 0
		, FP입보현황계				int				default 0
		, FP입보현황계_금액			numeric(18, 0)	default 0
		, 미입보					int				default 0
		, 입보율					numeric(18, 2)	default 0.00
	
		, 순서						numeric(18, 0)	default 0
		, 레벨						int				default 0
		)
	
	create table #TAMP_임시집계( 
		본부						varchar(10)
		, 본부명					varchar(50)
		, 지사						varchar(10)
		, 지사명					varchar(50)
		, 지점						varchar(10)
		, 지점명					varchar(50)
		, 팀						varchar(10)
		, 팀명						varchar(50)
		, 직상점포코드              varchar(10)

		, 사원코드					varchar(10)
		, 사원명					varchar(50)
		, 연령대					varchar(10)
		, 입사년차					varchar(10)
		, 위촉차월					varchar(10)	

		, 재적						int				default 0
		, 특별위촉재적				int				default 0
	
		, 보증보험					int				default 0
		, 보증보험_금액				numeric(18, 0)	default 0
		, 어음공증					int				default 0
		, 어음공증_금액				numeric(18, 0)	default 0
		, 근저당설정				int				default 0
		, 근저당설정_금액			numeric(18, 0)	default 0
		, 질권설정					int				default 0
		, 질권설정_금액				numeric(18, 0)	default 0
		, 현금예치					int				default 0
		, 현금예치_금액				numeric(18, 0)	default 0
		, 기타						int				default 0
		, 기타_금액					numeric(18, 0)	default 0
		, FP입보현황계				int				default 0
		, FP입보현황계_금액			numeric(18, 0)	default 0
		, 미입보					int				default 0
		, 입보율					numeric(18, 2)	default 0.00
	
	
		, 순서						numeric(18, 0)	default 0
		, 레벨						int				default 0
		)
	

	create table #TAMP_입보집계_임시 (
	 사원코드			varchar(10)
	--,사원명				varchar(30)
	,보증보험			int				default 0
	,보증보험_금액		numeric(18, 0)	default 0
					
	,어음공증			int				default 0
	,어음공증_금액		numeric(18, 0)	default 0
						
	,근저당설정			int				default 0
	,근저당설정_금액	numeric(18, 0)	default 0
					
	,질권설정			int				default 0
	,질권설정_금액		numeric(18, 0)	default 0
						
	,현금예치			int				default 0
	,현금예치_금액		numeric(18, 0)	default 0
						
	,기타				int				default 0
	,기타_금액			numeric(18, 0)	default 0
	)


	create table #TAMP_입보집계 (
	 사원코드			varchar(10)
	--,사원명				varchar(30)
	,보증보험			int				default 0
	,보증보험_금액		numeric(18, 0)	default 0
					
	,어음공증			int				default 0
	,어음공증_금액		numeric(18, 0)	default 0
						
	,근저당설정			int				default 0
	,근저당설정_금액	numeric(18, 0)	default 0
					
	,질권설정			int				default 0
	,질권설정_금액		numeric(18, 0)	default 0
						
	,현금예치			int				default 0
	,현금예치_금액		numeric(18, 0)	default 0
						
	,기타				int				default 0
	,기타_금액			numeric(18, 0)	default 0
	)

	-- 2017.02.10 s
	/*
	CREATE TABLE #BR_GUARANTEE_SHORTS_BRANCH_VER3 (
	 업적년월				NVARCHAR(6) NOT NULL,
	 점포코드				NVARCHAR(10) NOT NULL,
	 본점여부				NVARCHAR(1) NOT NULL DEFAULT 'F',
	 점포구분				NVARCHAR(10) NULL DEFAULT NULL,
	 점포장					NVARCHAR(30) NULL DEFAULT NULL,
	 지사장확약서			NVARCHAR(1) NULL DEFAULT NULL,
	 설립승인일				NVARCHAR(8) NULL DEFAULT NULL,
	 영업월					SMALLINT NOT NULL DEFAULT '0',
	 확정액3분의1			NUMERIC(18,0) NOT NULL DEFAULT '0',
	 산출액3분의1			NUMERIC(18,0) NOT NULL DEFAULT '0',
	 입보총액				NUMERIC(18,0) NOT NULL DEFAULT '0',
	 입보율					NUMERIC(10,4) NOT NULL DEFAULT '0',
	 과부족3분의1			NUMERIC(18,0) NOT NULL DEFAULT '0',
	 전월수수료				NUMERIC(18,0) NOT NULL DEFAULT '0',
	 전전월수수료			NUMERIC(18,0) NOT NULL DEFAULT '0',
	 전전전월수수료			NUMERIC(18,0) NOT NULL DEFAULT '0',
	 직3평균수수료			NUMERIC(18,0) NOT NULL DEFAULT '0',
	 당월예상수수료			NUMERIC(18,0) NOT NULL DEFAULT '0',
	 최고수수료년월			NVARCHAR(6) NULL DEFAULT NULL,
	 최고수수료금액			NUMERIC(18,0) NOT NULL DEFAULT '0',
	 근저당권				NUMERIC(18,0) NOT NULL DEFAULT '0',
	 근저당과부족			NUMERIC(18,0) NOT NULL DEFAULT '0',
	 질권설정				NUMERIC(18,0) NOT NULL DEFAULT '0',
	 현금예치				NUMERIC(18,0) NOT NULL DEFAULT '0',
	 회사주식				NUMERIC(18,0) NOT NULL DEFAULT '0',
	 미지급총액				NUMERIC(18,0) NOT NULL DEFAULT '0',
	 위험충당금				NUMERIC(18,0) NOT NULL DEFAULT '0',
	 위험충당금환급			NUMERIC(18,0) NOT NULL DEFAULT '0',
	 위험충당금잔액			NUMERIC(18,0) NOT NULL DEFAULT '0',
	 직3평균수수료20p		NUMERIC(18,0) NOT NULL DEFAULT '0',
	 협회등록지점담보합계	NUMERIC(18,0) NOT NULL DEFAULT '0',
	 협회미등록지점담보합계	NUMERIC(18,0) NOT NULL DEFAULT '0'
	)
	*/


	CREATE NONCLUSTERED INDEX idx_FP입보현황 on #TAMP_FP입보현황(사원코드);
	CREATE NONCLUSTERED INDEX idx_임시집계 on #TAMP_임시집계(사원코드);
	CREATE NONCLUSTERED INDEX idx_입보집계_임시 on #TAMP_입보집계_임시(사원코드);
	CREATE NONCLUSTERED INDEX idx_입보집계 on #TAMP_입보집계(사원코드);
	--CREATE NONCLUSTERED INDEX idx_BR_GUARANTEE_SHORTS_BRANCH_VER3 on #BR_GUARANTEE_SHORTS_BRANCH_VER3(업적년월, 점포코드);

	/************************************************************************************************************************************************************************************
	  1.사원집계
	*************************************************************************************************************************************************************************************/
	/*-- 입사년차 구하기.. 2016.11.02 사원마스터 입사일자로 입사년차구하기...
		
	SELECT A.사원코드, (CASE WHEN MIN(A.협회등록일자) = '' THEN MAX(A.협회등록일자) ELSE MIN(A.협회등록일자) END) 협회등록일자 --MIN(A.협회등록일자) 협회등록일자
	INTO #TAMP_입사년차
	FROM 사원_생손보협회등록말소이력 a
	LEFT OUTER JOIN 사원마스터 b ON A.사원코드 = B.사원코드
	GROUP BY A.사원코드  
	*/
	-- drop table #TAMP_입사년차
	-- drop table #TAMP_사원집계

	SELECT	사원코드, convert(int,((DATEDIFF (MM, CAST (MIN(A.협회등록일자) AS DATETIME), GETDATE ())))) AS 위촉차월
 	INTO	#TAMP_위촉차월
	FROM	사원_생손보협회등록말소이력 a(nolock)
	GROUP BY A.사원코드  
	
	 
	SELECT	HM.본부, HM.단축본부명, isnull(HM.지사,'') 지사, isnull(HM.지사명,'') 지사명, isnull(HM.지점,'') 지점, isnull(HM.지점명,'') 지점명, isnull(HM.팀,'') 팀, 
	        isnull(HM.팀명,'') 팀명,HM.직상점포코드, HM.사원코드, HM.사원명
			
			, CASE WHEN ISNULL(HM.주민번호,'')='' THEN 0 ELSE datediff(yy,left(case(substring(HM.주민번호,7,1)) when '0' then '18'+HM.주민번호 
																when '9' then '18'+HM.주민번호 
																when '3' then '20'+HM.주민번호 
																when '4' then '20'+HM.주민번호 else '19'+HM.주민번호 end,8),convert(char(8),getdate(),112)) END as 나이
														
			
			-- 20170320 s 입사연차가 0차월부터 시작해서 1차월부터로 변경
			-- , convert(int,((DATEDIFF (Y, CAST (HM.입사일자 AS DATETIME), GETDATE ())) /365)) + 1 AS 입사년차 -- 2016.11.02 사원마스터 입사일자로 입사년차구하기...
			--, case when isdate(HM.입사일자)=0 then 1			       
			--       else convert(int,((DATEDIFF (Y, CAST (HM.입사일자 AS DATETIME), GETDATE ())) /365)) + 1 end
			-- AS 입사년차 -- 2016.11.02 사원마스터 입사일자로 입사년차구하기...
			, '0' AS 입사년차
			,isnull( D.위촉차월, 1)  위촉차월 
	
			, 1 AS 재적

			, 0 AS 특별위촉

			, CM.순서3
	INTO	#TAMP_사원집계 
	 
	  
	
	FROM    사원마스터V					             HM(nolock)	 
			inner JOIN 사원_상세1					 HD(nolock)	ON HM.사원코드 = HD.사원코드
			LEFT OUTER JOIN #TAMP_위촉차월				D			ON HM.사원코드 = D.사원코드 			
			LEFT OUTER JOIN 점포마스터v					CM(nolock)	ON HM.직상점포코드 = CM.점포코드
     where isnull(HM.퇴직여부, 'F') like @재직구분 +'%'

	-- where isnull(HM.퇴직여부, 'F') like @재직구분 +'%'
	--WHERE	ISNULL(CM.실적포함여부,'F') = 'F'
	 


	/*

	SELECT	HM.본부, HM.단축본부명, isnull(HM.지사,'') 지사, isnull(HM.지사명,'') 지사명, isnull(HM.지점,'') 지점, isnull(HM.지점명,'') 지점명, isnull(HM.팀,'') 팀, isnull(HM.팀명,'') 팀명,HM.직상점포코드, HM.사원코드, HM.사원명
			
			, CASE WHEN ISNULL(HM.주민번호,'')='' THEN 0 ELSE datediff(yy,left(case(substring(HM.주민번호,7,1)) when '0' then '18'+HM.주민번호 
																when '9' then '18'+HM.주민번호 
																when '3' then '20'+HM.주민번호 
																when '4' then '20'+HM.주민번호 else '19'+HM.주민번호 end,8),convert(char(8),getdate(),112)) END as 나이
														
			
			-- 20170320 s 입사연차가 0차월부터 시작해서 1차월부터로 변경
			, convert(int,((DATEDIFF (Y, CAST (HM.입사일자 AS DATETIME), GETDATE ())) /365)) + 1 AS 입사년차 -- 2016.11.02 사원마스터 입사일자로 입사년차구하기...
			
			, D.위촉차월 
	
			, C.재적수 AS 재적

			, ISNULL(C.특별위촉여부,0) AS 특별위촉


			, CM.순서3
	INTO	#TAMP_사원집계 
	 
	
	FROM	F_재적기준_사용인코드_전체기준(@조회일자)	C
	        inner JOIN 사원마스터V					    HM(nolock)	ON C.사원코드 = HM.사원코드 and  isnull(HM.퇴직여부, 'F') like 'F' +'%'
			LEFT OUTER JOIN 사원_상세1					HD(nolock)	ON C.사원코드 = HD.사원코드
			LEFT OUTER JOIN #TAMP_위촉차월				D			ON C.사원코드 = D.사원코드 			
			LEFT OUTER JOIN 점포마스터v					CM(nolock)	ON HM.직상점포코드 = CM.점포코드


*/



	/*
	FROM	사원마스터V HM(nolock)
			LEFT OUTER JOIN 사원_상세1	HD(nolock) ON HM.사원코드 = HD.사원코드
			LEFT OUTER JOIN F_재적기준_사용인코드_전체기준(@조회일자) C ON HM.사원코드 = C.사원코드 -- convert(varchar(8),getDate(),112)
			LEFT OUTER JOIN #TAMP_위촉차월 D ON HM.사원코드 = D.사원코드 
			LEFT OUTER JOIN 점포마스터 CM(nolock) ON HM.직상점포 = CM.점포코드
			--LEFT OUTER JOIN #TAMP_입사년차 B ON HM.사원코드 = B.사원코드

	
	WHERE	ISNULL(C.사원코드,'') <> ''
	*/
	--ISNULL(HM.퇴직여부,'F') = 'F'
	--AND		ISNULL(C.재적수,0) = 1
 
	 

	CREATE NONCLUSTERED INDEX idx_사원집계 on #TAMP_사원집계(사원코드);


	/************************************************************************************************************************************************************************************
	  2.입보집계
	*************************************************************************************************************************************************************************************/
	insert into #TAMP_입보집계_임시
	SELECT  a.사원코드--, 사원명
			 
			, isnull(count(distinct(case when 가입방식 = 'A' then a.사원코드 else null end)), 0)							AS 보증보험
			, sum(case when 가입방식 = 'A' then isnull(가입금액,0) else 0 end)											AS 보증보험_금액

			, isnull(count(distinct(case when 가입방식 IN ('F') then a.사원코드 else null end)), 0)			AS 어음공증
			, sum(case when 가입방식 in ('F') then isnull(가입금액,0) else 0 end)							AS 어음공증_금액
			
			, isnull(count(distinct(case when 가입방식 = 'C' then a.사원코드 else null end)), 0) 							AS 근저당설정
			, sum(case when 가입방식 = 'C' then isnull(가입금액,0) else 0 end)											AS 근저당설정_금액

			, isnull(count(distinct(case when 가입방식 = 'D' then a.사원코드 else null end)), 0)							AS 질권설정
			, sum(case when 가입방식 = 'D' then isnull(가입금액,0) else 0 end)											AS 질권설정_금액

			, isnull(count(distinct(case when 가입방식 = 'E' then a.사원코드 else null end)), 0)							AS 현금예치
			, sum(case when 가입방식 = 'E' then isnull(가입금액,0) else 0 end)											AS 현금예치_금액

			, isnull(count(distinct(case when 가입방식 = 'Z' then a.사원코드 else null end)), 0)							AS 기타
			, sum(case when 가입방식 = 'Z' then isnull(가입금액,0) else 0 end)											AS 기타_금액

	 --INTO	#TAMP_입보집계	 
	
	FROM	사원_FP입보관리 (nolock) a	
		    inner join 사원마스터 b on a.사원코드 = b.사원코드 and isnull(b.퇴직여부, 'F') like @재직구분 +'%'

	WHERE	CONVERT(NVARCHAR(8), GETDATE(), 112) BETWEEN 보험시작일 AND 보험종료일 -- @조회일자
	AND		심사상태 = 'S02' 
	and		보험상태 = 'IS8701'
	 
	GROUP BY  a.사원코드 --, 사원명

	 
	-----------------------------------------------------------------------------------
	-- 2017.01.11 점포장 입보추가 
	insert into #TAMP_입보집계_임시
	SELECT  B.협회등록지점장코드--, B.협회등록지점장명
	,		0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, A.입보총액

	FROM	BR_GUARANTEE_SHORTS_BRANCH_FP입보	A(nolock)
			LEFT OUTER JOIN 점포마스터		B ON A.점포코드 = B.점포코드
			
	WHERE	A.업적년월 = @업적년월
	AND		ISNULL(A.입보총액,0) <> 0



	insert into #TAMP_입보집계
	SELECT	사원코드
	,		CASE WHEN ISNULL(SUM(보증보험),0) > 0 THEN 1 ELSE 0 END  
	,		ISNULL(SUM(보증보험_금액),0)

	,		CASE WHEN ISNULL(SUM(어음공증),0) > 0 THEN 1 ELSE 0 END  
	,		ISNULL(SUM(어음공증_금액),0)

	,		CASE WHEN ISNULL(SUM(근저당설정),0) > 0 THEN 1 ELSE 0 END  
	,		ISNULL(SUM(근저당설정_금액),0)

	,		CASE WHEN ISNULL(SUM(질권설정),0) > 0 THEN 1 ELSE 0 END
	,		ISNULL(SUM(질권설정_금액),0)
	
	,		CASE WHEN ISNULL(SUM(현금예치),0) > 0 THEN 1 ELSE 0 END
	,		ISNULL(SUM(현금예치_금액),0)

	,		CASE WHEN ISNULL(SUM(기타),0) > 0 THEN 1 ELSE 0 END
	,		ISNULL(SUM(기타_금액),0)
	FROM	#TAMP_입보집계_임시

	GROUP BY 사원코드
	 
	
	/************************************************************************************************************************************************************************************
	  3.임시집계
	*************************************************************************************************************************************************************************************/

	
	IF @구분값 = 'A'		BEGIN	SET @시작년차 = 0 SET @종료년차 = 40 END
	else IF @구분값 < = '5' BEGIN	SET @시작년차 = 0 SET @종료년차 =  convert(int,@구분값)  END
	else IF @구분값  = 'B'  BEGIN	SET @시작년차 = 5 SET @종료년차 =  40 END
 

	INSERT INTO #TAMP_임시집계 	 
	SELECT  isnull(A.본부,'') 본부, isnull(A.단축본부명,'') 단축본부명, 
	        isnull(A.지사,'') 지사, isnull(A.지사명,'') 지사명, 
			isnull(A.지점,'') 지점, isnull(A.지점명,'') 지점명,
			isnull(A.팀,'') 팀, isnull(A.팀명,'') 팀명,
			A.직상점포코드,  A.사원코드, A.사원명, A.나이, 
	          convert(varchar(10),A.입사년차) as 입사년차, convert(varchar(10),A.위촉차월) as 위촉차월, A.재적, A.특별위촉

			, isnull(B.보증보험,0)			AS  보증보험
			, isnull(B.보증보험_금액,0)		AS	보증보험_금액		
			, isnull(B.어음공증,0)			AS	어음공증		
			, isnull(B.어음공증_금액,0)		AS	어음공증_금액
			, isnull(B.근저당설정,0)		AS	근저당설정	
			, isnull(B.근저당설정_금액,0)	AS	근저당설정_금액
			, isnull(B.질권설정,0)			AS	질권설정
			, isnull(B.질권설정_금액,0)		AS	질권설정_금액
			, isnull(B.현금예치,0)			AS	현금예치
			, isnull(B.현금예치_금액,0)		AS	현금예치_금액
			, isnull(B.기타,0)				AS	기타
			, isnull(B.기타_금액,0)			AS	기타_금액

			, CASE WHEN (isnull(b.보증보험, 0) + isnull(b.어음공증, 0) + isnull(b.근저당설정, 0) + isnull(b.질권설정, 0)+ isnull(b.현금예치, 0)+ isnull(b.기타, 0)) > 0 THEN 1 ELSE 0 END	AS	FP입보현황계				
			, isnull(b.보증보험_금액, 0) + isnull(b.어음공증_금액, 0) + isnull(b.근저당설정_금액, 0) + isnull(b.질권설정_금액, 0)+ isnull(b.현금예치_금액, 0)+ isnull(b.기타_금액, 0)   AS  FP입보현황계_금액

			, case when isnull(B.사원코드, '') = '' then 1 else 0 end 미입보
			
			, 0
			
			
			, A.순서3, 5 레벨
	
	FROM	#TAMP_사원집계 A
			LEFT OUTER JOIN #TAMP_입보집계 B ON A.사원코드 = B.사원코드

 
	where	a.입사년차   BETWEEN @시작년차 AND @종료년차

	 
			
	
	/************************************************************************************************************************************************************************************
	  4.회사계	순서 0, 레벨 0
	*************************************************************************************************************************************************************************************/

	INSERT INTO #TAMP_회사계 
	SELECT  '' 점포코드, '' 본부, '회사계' 본부명, '' 지사, '' 지사명, '' 지점, '' 지점명, '' 팀, '' 팀명, '' 직상점포코드,'' 사원코드, '' 사원명, '' AS 나이,'' AS 입사년차, '' AS 위촉차월, '' 영업유무, SUM(재적) AS 재적, SUM(특별위촉재적) AS 특별위촉재적

			, SUM(보증보험)			AS  보증보험
			, SUM(보증보험_금액)	AS	보증보험_금액		
			, SUM(어음공증)			AS	어음공증		
			, SUM(어음공증_금액)	AS	어음공증_금액
			, SUM(근저당설정)		AS	근저당설정	
			, SUM(근저당설정_금액)	AS	근저당설정_금액
			, SUM(질권설정)			AS	질권설정
			, SUM(질권설정_금액)	AS	질권설정_금액
			, SUM(현금예치)			AS	현금예치
			, SUM(현금예치_금액)	AS	현금예치_금액
			, SUM(기타)				AS	기타
			, SUM(기타_금액)		AS	기타_금액

			, SUM(FP입보현황계)		 AS	FP입보현황계				
			, SUM(FP입보현황계_금액) AS  FP입보현황계_금액

			, SUM(미입보)			AS 미입보
			
			, 0 
			
			, 0 순서, 0 레벨

	FROM	#TAMP_임시집계
 
	
	-- 입보율, 순서 셋팅 ================================================================================================================================================================

	UPDATE	#TAMP_회사계
	SET		입보율 =  case when 재적 <> 0 then (convert(numeric(18, 2),FP입보현황계) / convert(numeric(18, 2),재적)) * 100 else 0 end
	WHERE	본부명 = '회사계'


	/************************************************************************************************************************************************************************************
	  5.본부계	레벨 1 
	*************************************************************************************************************************************************************************************/

	INSERT INTO #TAMP_FP입보현황	 
	SELECT 본부 점포코드, 본부, 본부명, '' 지사, '' 지사명, '' 지점, '' 지점명, '' 팀, '' 팀명, '' 직상점포코드, '' 사원코드, '' 사원명, '' AS 나이, '' AS 입사년차, '' AS 위촉차월, '' 영업유무, SUM(재적) AS 재적, SUM(특별위촉재적) AS 특별위촉재적

			, SUM(보증보험)			AS  보증보험
			, SUM(보증보험_금액)	AS	보증보험_금액		
			, SUM(어음공증)			AS	어음공증		
			, SUM(어음공증_금액)	AS	어음공증_금액
			, SUM(근저당설정)		AS	근저당설정	
			, SUM(근저당설정_금액)	AS	근저당설정_금액
			, SUM(질권설정)			AS	질권설정
			, SUM(질권설정_금액)	AS	질권설정_금액
			, SUM(현금예치)			AS	현금예치
			, SUM(현금예치_금액)	AS	현금예치_금액
			, SUM(기타)				AS	기타
			, SUM(기타_금액)		AS	기타_금액

			, SUM(FP입보현황계)		 AS	FP입보현황계				
			, SUM(FP입보현황계_금액) AS  FP입보현황계_금액

			, SUM(미입보)			AS 미입보
			
			, 0 
			
			, 1 순서, 1 레벨

	FROM	#TAMP_임시집계


	WHERE	본부  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 본부 FROM 점포마스터v WHERE 점포코드 = @점포코드) END +'%'

	GROUP BY 본부, 본부명
 
	-- 입보율, 순서 셋팅 ================================================================================================================================================================

	UPDATE	#TAMP_FP입보현황 
	SET		입보율 =  case when 재적 <> 0 then (convert(numeric(18, 2),FP입보현황계) / convert(numeric(18, 2),재적)) * 100 else 0 end
			, 순서 = 순서3
	from	#TAMP_FP입보현황 a
			inner join 점포마스터v b(nolock) on a.본부 = b.점포코드 
	WHERE	a.본부 <> '' and a.지사 = '' and a.지점 = '' and a.팀 = '' and a.사원코드 = '' and 순서 = 1 and 레벨 = 1 

	/************************************************************************************************************************************************************************************
	  6.지사계	레벨 2 
	*************************************************************************************************************************************************************************************/
	INSERT INTO #TAMP_FP입보현황	 
	SELECT  지사 점포코드, 본부, 본부명, 지사, 지사명, '' 지점, '' 지점명, '' 팀, '' 팀명, '' 직상점포코드, '' 사원코드, '' 사원명, '' AS 나이, '' AS 입사년차, '' AS 위촉차월, '' 영업유무, SUM(재적) AS 재적, SUM(특별위촉재적) AS 특별위촉재적

			, SUM(보증보험)			AS  보증보험
			, SUM(보증보험_금액)	AS	보증보험_금액		
			, SUM(어음공증)			AS	어음공증		
			, SUM(어음공증_금액)	AS	어음공증_금액
			, SUM(근저당설정)		AS	근저당설정	
			, SUM(근저당설정_금액)	AS	근저당설정_금액
			, SUM(질권설정)			AS	질권설정
			, SUM(질권설정_금액)	AS	질권설정_금액
			, SUM(현금예치)			AS	현금예치
			, SUM(현금예치_금액)	AS	현금예치_금액
			, SUM(기타)				AS	기타
			, SUM(기타_금액)		AS	기타_금액

			, SUM(FP입보현황계)		 AS	FP입보현황계				
			, SUM(FP입보현황계_금액) AS  FP입보현황계_금액

			, SUM(미입보)			AS 미입보
			
			, 0 
			
			, 2 순서, 2 레벨

	FROM	#TAMP_임시집계

	WHERE	본부  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 본부 FROM 점포마스터v WHERE 점포코드 = @점포코드) END +'%'
	AND		지사  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 지사 FROM 점포마스터v WHERE 점포코드 = @점포코드) END +'%'

	GROUP BY 본부, 본부명, 지사, 지사명
 
	-- 입보율, 순서 셋팅 ================================================================================================================================================================
	UPDATE	#TAMP_FP입보현황 
	SET		입보율 =  case when 재적 <> 0 then (convert(numeric(18, 2),FP입보현황계) / convert(numeric(18, 2),재적)) * 100 else 0 end
 			, 순서 = 순서3	 
	from	#TAMP_FP입보현황 a
			inner join 점포마스터v b(nolock) on a.지사 = b.점포코드 
	WHERE	a.본부 <> '' and a.지사 <> '' and a.지점 = '' and a.팀 = '' and a.사원코드 = '' and 순서 = 2 and 레벨 = 2 


	/************************************************************************************************************************************************************************************
	  6.지점계	레벨 3, 점포영업유무 표시
	*************************************************************************************************************************************************************************************/
	INSERT INTO #TAMP_FP입보현황	 
	SELECT  A.지점 점포코드, A.본부, A.본부명, A.지사, A.지사명, A.지점, A.지점명, '' 팀, '' 팀명, '' 직상점포코드,'' 사원코드, '' 사원명, '' AS 나이, '' AS 입사년차, '' AS 위촉차월
			, (CASE WHEN B.점포영업유무 = 'T' THEN 'O' ELSE 'X' END)	AS  영업유무
			, SUM(A.재적) AS 재적, SUM(A.특별위촉재적) AS 특별위촉재적

			, SUM(A.보증보험)			AS  보증보험
			, SUM(A.보증보험_금액)	AS	보증보험_금액		
			, SUM(A.어음공증)			AS	어음공증		
			, SUM(A.어음공증_금액)	AS	어음공증_금액
			, SUM(A.근저당설정)		AS	근저당설정	
			, SUM(A.근저당설정_금액)	AS	근저당설정_금액
			, SUM(A.질권설정)			AS	질권설정
			, SUM(A.질권설정_금액)	AS	질권설정_금액
			, SUM(A.현금예치)			AS	현금예치
			, SUM(A.현금예치_금액)	AS	현금예치_금액
			, SUM(A.기타)				AS	기타
			, SUM(A.기타_금액)		AS	기타_금액

			, SUM(A.FP입보현황계)		 AS	FP입보현황계				
			, SUM(A.FP입보현황계_금액) AS  FP입보현황계_금액

			, SUM(A.미입보)			AS 미입보
			
			, 0 
			
			, 3 순서, 3 레벨

	FROM	#TAMP_임시집계				A
			left outer join 점포마스터v	B(nolock) ON A.지점 = B.점포코드

	WHERE	A.본부  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 본부 FROM 점포마스터v WHERE 점포코드 = @점포코드) END +'%'
	AND		A.지사  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 지사 FROM 점포마스터v WHERE 점포코드 = @점포코드) END +'%'
	AND		A.지점  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 지점 FROM 점포마스터v WHERE 점포코드 = @점포코드) END +'%'

	GROUP BY A.본부, A.본부명, A.지사, A.지사명, A.지점, A.지점명, B.점포영업유무
 
	-- 입보율, 순서 셋팅 ================================================================================================================================================================
	UPDATE	#TAMP_FP입보현황 
	SET		입보율 =  case when 재적 <> 0 then (convert(numeric(18, 2),FP입보현황계) / convert(numeric(18, 2),재적)) * 100 else 0 end
 			, 순서 = 순서3	 
	from	#TAMP_FP입보현황 a
			inner join 점포마스터v b(nolock) on a.지점 = b.점포코드 
	WHERE	a.본부 <> '' and a.지사 <> '' and a.지점 <> '' and a.팀 = '' and a.사원코드 = '' and 순서 = 3 and 레벨 = 3 


	/************************************************************************************************************************************************************************************
	  7.팀계	레벨 4
	*************************************************************************************************************************************************************************************/
	INSERT INTO #TAMP_FP입보현황	 
	SELECT  팀 점포코드, 본부, 본부명, 지사, 지사명, 지점, 지점명, 팀, 팀명, '' 직상점포코드,'' 사원코드, '' 사원명, '' AS 나이, '' AS 입사년차, '' AS 위촉차월, '' 영업유무, SUM(재적) AS 재적, SUM(특별위촉재적) AS 특별위촉재적

			, SUM(보증보험)			AS  보증보험
			, SUM(보증보험_금액)	AS	보증보험_금액		
			, SUM(어음공증)			AS	어음공증		
			, SUM(어음공증_금액)	AS	어음공증_금액
			, SUM(근저당설정)		AS	근저당설정	
			, SUM(근저당설정_금액)	AS	근저당설정_금액
			, SUM(질권설정)			AS	질권설정
			, SUM(질권설정_금액)	AS	질권설정_금액
			, SUM(현금예치)			AS	현금예치
			, SUM(현금예치_금액)	AS	현금예치_금액
			, SUM(기타)				AS	기타
			, SUM(기타_금액)		AS	기타_금액

			, SUM(FP입보현황계)		 AS	FP입보현황계				
			, SUM(FP입보현황계_금액) AS  FP입보현황계_금액

			, SUM(미입보)			AS 미입보
			
			, 0 
			
			, 4 순서, 4 레벨

	FROM	#TAMP_임시집계

	WHERE	본부  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 본부 FROM 점포마스터v WHERE 점포코드 = @점포코드) END +'%'
	AND		지사  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 지사 FROM 점포마스터v WHERE 점포코드 = @점포코드) END +'%'
	AND		지점  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 지점 FROM 점포마스터v WHERE 점포코드 = @점포코드) END +'%'
	AND		팀	  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 팀 FROM 점포마스터v WHERE 점포코드 = @점포코드) END +'%'


	GROUP BY 본부, 본부명, 지사, 지사명, 지점, 지점명, 팀, 팀명

	-- 입보율, 순서 셋팅 ================================================================================================================================================================
	UPDATE	#TAMP_FP입보현황 
	SET		입보율 =  case when 재적 = 0 then 0 else (convert(numeric(18, 2),FP입보현황계) / convert(numeric(18, 2),재적)) * 100 end
 			, 순서 = 순서3	 
	from	#TAMP_FP입보현황 a
			inner join 점포마스터v b(nolock) on a.팀 = b.점포코드 
	WHERE	a.본부 <> '' and a.지사 <> '' and a.지점 <> '' and a.팀 <> '' and a.사원코드 = '' and 순서 = 4 and 레벨 = 4

	
	/************************************************************************************************************************************************************************************
	  8.FP별	레벨 5
	*************************************************************************************************************************************************************************************/

	-- FP
	INSERT INTO #TAMP_FP입보현황	 
	SELECT  A.팀 점포코드, A.본부, A.본부명, A.지사, A.지사명, A.지점, A.지점명, A.팀, A.팀명, A.직상점포코드, A.사원코드, A.사원명
			
			, CASE WHEN LEFT(A.연령대,1) = '1' THEN '10대'
			 	   WHEN	LEFT(A.연령대,1) = '2' THEN '20대'
				   WHEN	LEFT(A.연령대,1) = '3' THEN '30대'
				   WHEN	LEFT(A.연령대,1) = '4' THEN '40대'
				   WHEN	LEFT(A.연령대,1) = '5' THEN '50대'
				   WHEN	LEFT(A.연령대,1) = '6' THEN '60대'	
				   WHEN	LEFT(A.연령대,1) = '7' THEN '70대'
				   WHEN	LEFT(A.연령대,1) = '0' THEN 'X'
				   ELSE '80대이상' END 연령대		
			, convert(varchar(10),A.입사년차) as 입사년차
			, convert(varchar(10),A.위촉차월) as 위촉차월

			, '' 영업유무 
			, A.재적
			, A.특별위촉재적

			, A.보증보험			
			, A.보증보험_금액		
			, A.어음공증			
			, A.어음공증_금액		
			, A.근저당설정		
			, A.근저당설정_금액	
			, A.질권설정			
			, A.질권설정_금액		
			, A.현금예치			
			, A.현금예치_금액		
			, A.기타				
			, A.기타_금액			

			, A.FP입보현황계			
			, A.FP입보현황계_금액 

			, A.미입보			
			
			, 0				AS  입보율 
			
			, A.순서, 5 레벨

	FROM	#TAMP_임시집계	A
		--	INNER JOIN #TAMP_입사년차 B ON A.사원코드 = B.사원코드
     inner join F_ORG_TopDown_과거시점조직연동(@점포코드,@조회년월) b on a.직상점포코드 = b.점포코드 
/*
	WHERE	본부  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 본부 FROM 점포마스터v WHERE 점포코드 = @점포코드) END +'%'
	AND		지사  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 지사 FROM 점포마스터v WHERE 점포코드 = @점포코드) END +'%'
	AND		지점  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 지점 FROM 점포마스터v WHERE 점포코드 = @점포코드) END +'%'
	AND		팀	  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 팀	 FROM 점포마스터v WHERE 점포코드 = @점포코드) END +'%'
*/
	

	/************************************************************************************************************************************************************************************
	  9.최종 쿼리
	*************************************************************************************************************************************************************************************/

	SELECT * FROM (

	SELECT  *

	FROM	#TAMP_회사계

	UNION ALL

	SELECT	A.* 
	FROM	#TAMP_FP입보현황 A 
	where 순서 > 10 -- (4)
		--	INNER JOIN F_ORG_TopDown(@점포코드) CD ON A.점포코드 = CD.점포코드
	
	

	) L

	order by L.순서, L.레벨, L.사원명


 

	 
END

