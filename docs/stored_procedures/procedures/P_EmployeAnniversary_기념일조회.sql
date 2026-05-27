

CREATE PROC [dbo].[P_EmployeAnniversary_기념일조회]
/*========================================================*/
-- 작성일	:	2014.04.10
-- 작성자	:	OH.J.S
-- 설명		:	기념일 조회
-- 변경내용	:	협회등록된 지점만 대상
--				관리자 대상 (본사임직원, 지사장, 지사총무, 지점장, 지점총무중 4대보험 가입자만 나머지 제외)
--				2014.04.29
--				4대보험가입자 전체 OR 지사장 전체 OR 협회등록된 지점장
--				
--				2016.06.테이블만 바꿈
-- EXEC P_EmployeAnniversary_기념일조회 '0000000001','201507'
/*========================================================*/
 @점포코드			AS NVARCHAR(10)
,@년월				AS NVARCHAR(6)   
AS

DECLARE	@YYYY1		AS	NVARCHAR(4)
,		@YYYY2		AS	NVARCHAR(4)
;

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON; 


--SET	@YYYY1 = CONVERT(NVARCHAR(4), GETDATE(), 112);
--음력으로 현재년도 조회
SET	@YYYY1 = LEFT(REPLACE(dbo.UFN_GET_LunarToSolar(SUBSTRING(CONVERT(NVARCHAR(8), GETDATE(), 112),1,4),1),'.','-'), 4);
SET	@YYYY2 = LEFT(REPLACE(SUBSTRING(CONVERT(NVARCHAR(8), GETDATE(), 112),1,4),'.','-'), 4);

	--
	SELECT	OT.단축본부명 as 본부명
	,		OT.지사명
	,		OT.지점명
		
	,		OT.지점
	
	,		HU.사원코드
	,		HU.사원명

	,		HU.주민번호		 

	,		REPLACE((SUBSTRING(HD.생년월일,1,4) + '-' + SUBSTRING(HD.생년월일,5,2) + '-' + SUBSTRING(HD.생년월일,7,2)),'--','')	AS 생년월일
	,		ISNULL(HD.음양력구분_HU48, '') AS 음양력구분
	/*
	,		REPLACE(
			CASE WHEN ISDATE(HD.생년월일) = 1
			THEN	CASE WHEN ISNULL(HD.음양력구분_HU48, '1') = '1'
					THEN
							--REPLACE((SUBSTRING(HD.생년월일,1,4) + '-' + SUBSTRING(HD.생년월일,5,2) + '-' + SUBSTRING(HD.생년월일,7,2)),'--','')
							REPLACE((@YYYY2 + '-' + SUBSTRING(HD.생년월일,5,2) + '-' + SUBSTRING(HD.생년월일,7,2)),'--','')
					--ELSE REPLACE(dbo.UFN_GET_LunarToSolar(HD.생년월일,0),'.','-')
					ELSE
							CASE WHEN LEFT(REPLACE(dbo.UFN_GET_LunarToSolar(@YYYY1+SUBSTRING(HD.생년월일,5,4),0),'.','-'), 4) <> @YYYY2
							THEN REPLACE(dbo.UFN_GET_LunarToSolar(@YYYY2+SUBSTRING(HD.생년월일,5,4),0),'.','-')
							ELSE REPLACE(dbo.UFN_GET_LunarToSolar(@YYYY1+SUBSTRING(HD.생년월일,5,4),0),'.','-')
							END
					--ELSE REPLACE(dbo.UFN_GET_LunarToSolar(SUBSTRING(HD.생년월일,1,4)+SUBSTRING(HD.생년월일,5,4),0),'.','-')
					END
			ELSE	''
			END,'-','')						AS 양력변환_생년월일
	,		SUBSTRING(
			REPLACE(
			CASE WHEN ISDATE(HD.생년월일) = 1
			THEN	CASE WHEN ISNULL(HD.음양력구분_HU48, '1') = '1'
					THEN
							REPLACE((@YYYY2 + '-' + SUBSTRING(HD.생년월일,5,2) + '-' + SUBSTRING(HD.생년월일,7,2)),'--','')
					--ELSE REPLACE(dbo.UFN_GET_LunarToSolar(HD.생년월일,0),'.','-')
					ELSE
							CASE WHEN LEFT(REPLACE(dbo.UFN_GET_LunarToSolar(@YYYY1+SUBSTRING(HD.생년월일,5,4),0),'.','-'), 4) <> @YYYY2
							THEN REPLACE(dbo.UFN_GET_LunarToSolar(@YYYY2+SUBSTRING(HD.생년월일,5,4),0),'.','-')
							ELSE REPLACE(dbo.UFN_GET_LunarToSolar(@YYYY1+SUBSTRING(HD.생년월일,5,4),0),'.','-')
							END
					--ELSE REPLACE(dbo.UFN_GET_LunarToSolar(SUBSTRING(HD.생년월일,1,4)+SUBSTRING(HD.생년월일,5,4),0),'.','-')
					END
			ELSE	''
			END,'-','')
			, 5, 4)							AS 양력변환_월일
	*/
	--2017.01.19
	,		REPLACE(
			CASE WHEN ISDATE(HD.생년월일) = 1
			THEN	CASE WHEN ISNULL(HD.음양력구분_HU48, '1') = '1'
					THEN
							REPLACE((@YYYY2 + '-' + SUBSTRING(HD.생년월일,5,2) + '-' + SUBSTRING(HD.생년월일,7,2)),'--','')
					ELSE
							CASE WHEN LEFT(REPLACE(dbo.UFN_GET_LunarToSolar2(@YYYY1+SUBSTRING(HD.생년월일,5,4),0,ISNULL(HD.윤달여부, 0)),'.','-'), 4) <> @YYYY2
							THEN REPLACE(dbo.UFN_GET_LunarToSolar2(@YYYY2+SUBSTRING(HD.생년월일,5,4),0,ISNULL(HD.윤달여부, 0)),'.','-')
							ELSE REPLACE(dbo.UFN_GET_LunarToSolar2(@YYYY1+SUBSTRING(HD.생년월일,5,4),0,ISNULL(HD.윤달여부, 0)),'.','-')
							END
					END
			ELSE	''
			END,'-','')						AS 양력변환_생년월일


	--2017.01.19
	,		SUBSTRING(
			REPLACE(
			CASE WHEN ISDATE(HD.생년월일) = 1
			THEN	CASE WHEN ISNULL(HD.음양력구분_HU48, '1') = '1'
					THEN
							REPLACE((@YYYY2 + '-' + SUBSTRING(HD.생년월일,5,2) + '-' + SUBSTRING(HD.생년월일,7,2)),'--','')
					ELSE
							CASE WHEN LEFT(REPLACE(dbo.UFN_GET_LunarToSolar2(@YYYY1+SUBSTRING(HD.생년월일,5,4),0,ISNULL(HD.윤달여부, 0)),'.','-'), 4) <> @YYYY2
							THEN REPLACE(dbo.UFN_GET_LunarToSolar2(@YYYY2+SUBSTRING(HD.생년월일,5,4),0,ISNULL(HD.윤달여부, 0)),'.','-')
							ELSE REPLACE(dbo.UFN_GET_LunarToSolar2(@YYYY1+SUBSTRING(HD.생년월일,5,4),0,ISNULL(HD.윤달여부, 0)),'.','-')
							END
					END
			ELSE	''
			END,'-','')
			, 5, 4)							AS 양력변환_월일



	,		HD.결혼기념일
	,		SUBSTRING(HD.결혼기념일, 5, 4)	AS 결혼월일
	,		HD.사대보험가입여부

	,		HU.직책코드	
	,		HD.휴대전화1
		+	HD.휴대전화2
		+	HD.휴대전화3				AS 전화번호
	,		HU.이메일
	,		HU.현주소1+' '+HU.현주소2	AS 현주소
	,		HU.현주소우편번호

	,		OT.우편번호					AS 직장_우편번호
	,		OT.주소						AS 직장_주소

	FROM	사원마스터													HU WITH(NOLOCK)  
			LEFT OUTER JOIN 사원_상세1									HD WITH(NOLOCK)	ON	HU.사원코드 = HD.사원코드  
			INNER JOIN	F_ORG_TopDown_과거시점조직연동(@점포코드,@년월)	OT ON	HU.점포코드 = OT.점포코드

		 
			 
	WHERE	ISNULL(HU.퇴직여부, 'F') = 'F' --퇴직자제외 2014.09.02 박종규 차장
	
	--AND		HU.CD_JOBRES IN ('A00','A01','A02','A03','A04','A05','G00','G01','G02','G03','G04','G05','B00','B01','B02','C00','C02','C03','E00','E01')
	----협회등록지점(본사는 협회등록과 관계없이 포함)
	--AND		(
	--		(AC.CD_COMPANY NOT IN ('AAAA','AAKG','AAKH') AND ISNULL(AC.OPENDT, '') <> '' AND ISNULL(AC.CLOSEDT, '') = '')
	--	OR
	--		(LEFT(BR.CD_DEPT, 3) = 'A00')	--(ISNULL(AC.CD_COMPANY, 'AAAA') IN ('AAAA','AAKG','AAKH'))
	--		)
	----4대보험 가입자
	----AND		HD.FOURINS_YN = 'T'

	----2014.04.29
	--AND		(
	--		HD.FOURINS_YN = 'T'
	--	OR
	--		(HD.FOURINS_YN = 'F' AND HU.CD_JOBRES = 'C00')
	--	OR
	--		(HD.FOURINS_YN = 'F' AND HU.CD_JOBRES = 'E00' AND ISDATE(AC.OPENDT) = 1 AND ISNULL(AC.CLOSEDT, '') = '')
	--		)

	--2016.08.18
	AND		(
			HD.사대보험가입여부 = 'T'
		OR
			(HU.직책코드 IN ('A00','A01','A02','A03','A04','A05','B00','C00','E00'))
		OR
			(HD.사대보험가입여부 = 'F' AND HU.직책코드 IN ('B02','C01','C02','C03','E01','E02') AND ISDATE(OT.협회신고일) = 1 AND ISNULL(OT.협회폐쇄일, '') = '')
			)

	AND		(
			SUBSTRING(
			CASE WHEN ISDATE(HD.생년월일) = 1
			THEN	CASE WHEN ISNULL(HD.음양력구분_HU48, '1') = '1'
					THEN
							--REPLACE((SUBSTRING(HD.생년월일,1,4) + '-' + SUBSTRING(HD.생년월일,5,2) + '-' + SUBSTRING(HD.생년월일,7,2)),'--','')
							REPLACE((@YYYY2 + '-' + SUBSTRING(HD.생년월일,5,2) + '-' + SUBSTRING(HD.생년월일,7,2)),'--','')
					--ELSE REPLACE(dbo.UFN_GET_LunarToSolar(HD.생년월일,0),'.','-')
					ELSE
							CASE WHEN LEFT(REPLACE(dbo.UFN_GET_LunarToSolar2(@YYYY1+SUBSTRING(HD.생년월일,5,4),0,ISNULL(HD.윤달여부, 0)),'.','-'), 4) <> @YYYY2
							THEN REPLACE(dbo.UFN_GET_LunarToSolar2(@YYYY2+SUBSTRING(HD.생년월일,5,4),0,ISNULL(HD.윤달여부, 0)),'.','-')
							ELSE REPLACE(dbo.UFN_GET_LunarToSolar2(@YYYY1+SUBSTRING(HD.생년월일,5,4),0,ISNULL(HD.윤달여부, 0)),'.','-')
							END
					--ELSE REPLACE(dbo.UFN_GET_LunarToSolar(SUBSTRING(HD.생년월일,1,4)+SUBSTRING(HD.생년월일,5,4),0),'.','-')
					END
			ELSE	''
			END
			, 6, 2) = SUBSTRING(@년월,5,2)
		OR	SUBSTRING(
			CASE WHEN ISDATE(HD.결혼기념일) = 1
			THEN	ISNULL(HD.결혼기념일, '')
			ELSE	''
			END
			, 5, 2) = SUBSTRING(@년월,5,2)
			)
	AND		OT.사용여부 = 'T'

	ORDER BY OT.순서3, HU.사원명
 
	
END

