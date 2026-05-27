-- =============================================
-- Author:		S.H.J
-- Create date: 2016.11.15
-- Description:	점포별 년간 업적 현황(본사) - 자료생성

-- EXEC P_ContractFluctuateBonsaReport_점포별년간업적현황_본사_자료생성 '2016','ADMIN'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractFluctuateBonsaReport_점포별년간업적현황_접수_자료생성]
 @BASE_YEAR				AS	NVARCHAR(4)

,@NO_REGIST				AS	NVARCHAR(10)
AS
 

DECLARE @FR_DAY_M01		AS	NVARCHAR(8)		--1월 시작일
,		@TO_DAY_MO1		AS	NVARCHAR(8)		--1월 종료일
,		@FR_DAY_M02		AS	NVARCHAR(8)		--2월 시작일
,		@TO_DAY_MO2		AS	NVARCHAR(8)		--2월 종료일
,		@FR_DAY_M03		AS	NVARCHAR(8)		--3월 시작일
,		@TO_DAY_MO3		AS	NVARCHAR(8)		--3월 종료일
,		@FR_DAY_M04		AS	NVARCHAR(8)		--4월 시작일
,		@TO_DAY_MO4		AS	NVARCHAR(8)		--4월 종료일
,		@FR_DAY_M05		AS	NVARCHAR(8)		--5월 시작일
,		@TO_DAY_MO5		AS	NVARCHAR(8)		--5월 종료일
,		@FR_DAY_M06		AS	NVARCHAR(8)		--6월 시작일
,		@TO_DAY_MO6		AS	NVARCHAR(8)		--6월 종료일
,		@FR_DAY_M07		AS	NVARCHAR(8)		--7월 시작일
,		@TO_DAY_MO7		AS	NVARCHAR(8)		--7월 종료일
,		@FR_DAY_M08		AS	NVARCHAR(8)		--8월 시작일
,		@TO_DAY_MO8		AS	NVARCHAR(8)		--8월 종료일
,		@FR_DAY_M09		AS	NVARCHAR(8)		--9월 시작일
,		@TO_DAY_MO9		AS	NVARCHAR(8)		--9월 종료일
,		@FR_DAY_M10		AS	NVARCHAR(8)		--10월 시작일
,		@TO_DAY_M10		AS	NVARCHAR(8)		--10월 종료일
,		@FR_DAY_M11		AS	NVARCHAR(8)		--11월 시작일
,		@TO_DAY_M11		AS	NVARCHAR(8)		--11월 종료일
,		@FR_DAY_M12		AS	NVARCHAR(8)		--12월 시작일
,		@TO_DAY_M12		AS	NVARCHAR(8)		--12월 종료일
;

SET	@FR_DAY_M01	= @BASE_YEAR + '0101';
SET	@TO_DAY_MO1	= @BASE_YEAR + '0131';
SET	@FR_DAY_M02	= @BASE_YEAR + '0201';
SET	@TO_DAY_MO2	= @BASE_YEAR + '0231';
SET	@FR_DAY_M03	= @BASE_YEAR + '0301';
SET	@TO_DAY_MO3	= @BASE_YEAR + '0331';
SET	@FR_DAY_M04	= @BASE_YEAR + '0401';
SET	@TO_DAY_MO4	= @BASE_YEAR + '0431';
SET	@FR_DAY_M05	= @BASE_YEAR + '0501';
SET	@TO_DAY_MO5	= @BASE_YEAR + '0531';
SET	@FR_DAY_M06	= @BASE_YEAR + '0601';
SET	@TO_DAY_MO6	= @BASE_YEAR + '0631';
SET	@FR_DAY_M07	= @BASE_YEAR + '0701';
SET	@TO_DAY_MO7	= @BASE_YEAR + '0731';
SET	@FR_DAY_M08	= @BASE_YEAR + '0801';
SET	@TO_DAY_MO8	= @BASE_YEAR + '0831';
SET	@FR_DAY_M09	= @BASE_YEAR + '0901';
SET	@TO_DAY_MO9	= @BASE_YEAR + '0931';
SET	@FR_DAY_M10	= @BASE_YEAR + '1001';
SET	@TO_DAY_M10	= @BASE_YEAR + '1031';
SET	@FR_DAY_M11	= @BASE_YEAR + '1101';
SET	@TO_DAY_M11	= @BASE_YEAR + '1131';
SET	@FR_DAY_M12	= @BASE_YEAR + '1201';
SET	@TO_DAY_M12	= @BASE_YEAR + '1231';

BEGIN
	
	SET NOCOUNT ON;

	--기등록된데이터 삭제
	DELETE	
	FROM	BR_BRANCH_YEAR_NOTACCOUNT
	WHERE	ACCYYYY = @BASE_YEAR

	/****************************************************************************************/
--재적
	
	SELECT	CD_DEPT
	--재적
	,		JCOUNT_M01
	,		JCOUNT_M02
	,		JCOUNT_M03
	,		JCOUNT_M04
	,		JCOUNT_M05
	,		JCOUNT_M06
	,		JCOUNT_M07
	,		JCOUNT_M08
	,		JCOUNT_M09
	,		JCOUNT_M10
	,		JCOUNT_M11
	,		JCOUNT_M12
	--위촉
	,		WCOUNT_M01
	,		WCOUNT_M02
	,		WCOUNT_M03
	,		WCOUNT_M04
	,		WCOUNT_M05
	,		WCOUNT_M06
	,		WCOUNT_M07
	,		WCOUNT_M08
	,		WCOUNT_M09
	,		WCOUNT_M10
	,		WCOUNT_M11
	,		WCOUNT_M12
	--유실적
	,		UCOUNT_M01
	,		UCOUNT_M02
	,		UCOUNT_M03
	,		UCOUNT_M04
	,		UCOUNT_M05
	,		UCOUNT_M06
	,		UCOUNT_M07
	,		UCOUNT_M08
	,		UCOUNT_M09
	,		UCOUNT_M10
	,		UCOUNT_M11
	,		UCOUNT_M12
	--월납P
	,		MNAPP_M01
	,		MNAPP_M02
	,		MNAPP_M03
	,		MNAPP_M04
	,		MNAPP_M05
	,		MNAPP_M06
	,		MNAPP_M07
	,		MNAPP_M08
	,		MNAPP_M09
	,		MNAPP_M10
	,		MNAPP_M11
	,		MNAPP_M12
	--수수료
	,		PREM_M01
	,		PREM_M02
	,		PREM_M03
	,		PREM_M04
	,		PREM_M05
	,		PREM_M06
	,		PREM_M07
	,		PREM_M08
	,		PREM_M09
	,		PREM_M10
	,		PREM_M11
	,		PREM_M12
	--모집고
	,		MOJI_M01
	,		MOJI_M02
	,		MOJI_M03
	,		MOJI_M04
	,		MOJI_M05
	,		MOJI_M06
	,		MOJI_M07
	,		MOJI_M08
	,		MOJI_M09
	,		MOJI_M10
	,		MOJI_M11
	,		MOJI_M12
	--유지고
	,		YUJI_M01
	,		YUJI_M02
	,		YUJI_M03
	,		YUJI_M04
	,		YUJI_M05
	,		YUJI_M06
	,		YUJI_M07
	,		YUJI_M08
	,		YUJI_M09
	,		YUJI_M10
	,		YUJI_M11
	,		YUJI_M12

	INTO	#TEMP_임시자료
	FROM	(
			SELECT	J01.점포코드					AS CD_DEPT
			--재적
			,		COUNT(DISTINCT J01.사원코드)	AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			--FROM	DBO.[UFN_GET_ENROLLMENT_WITH_JOINCODE_FROMTO](@FR_DAY_M01, @TO_DAY_MO1)	J01
			FROM	DBO.[F_사원_사용인코드_전체](@TO_DAY_MO1)	J01
			GROUP BY J01.점포코드
			UNION ALL
			SELECT	J02.점포코드					AS CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		COUNT(DISTINCT J02.사원코드)	AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			--FROM	DBO.[UFN_GET_ENROLLMENT_WITH_JOINCODE_FROMTO](@FR_DAY_M02, @TO_DAY_MO2)	J02
			FROM	DBO.[F_사원_사용인코드_전체](@TO_DAY_MO2)	J02
			GROUP BY J02.점포코드
			UNION ALL
			SELECT	J03.점포코드					AS CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		COUNT(DISTINCT J03.사원코드)	AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			--FROM	DBO.[UFN_GET_ENROLLMENT_WITH_JOINCODE_FROMTO](@FR_DAY_M03, @TO_DAY_MO3)	J03
			FROM	DBO.[F_사원_사용인코드_전체](@TO_DAY_MO3)	J03
			GROUP BY J03.점포코드
			UNION ALL
			SELECT	J04.점포코드					AS CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		COUNT(DISTINCT J04.사원코드)	AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			--FROM	DBO.[UFN_GET_ENROLLMENT_WITH_JOINCODE_FROMTO](@FR_DAY_M04, @TO_DAY_MO4)	J04
			FROM	DBO.[F_사원_사용인코드_전체](@TO_DAY_MO4)	J04
			GROUP BY J04.점포코드
			UNION ALL
			SELECT	J05.점포코드					AS CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		COUNT(DISTINCT J05.사원코드)	AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			--FROM	DBO.[UFN_GET_ENROLLMENT_WITH_JOINCODE_FROMTO](@FR_DAY_M05, @TO_DAY_MO5)	J05
			FROM	DBO.[F_사원_사용인코드_전체](@TO_DAY_MO5)	J05
			GROUP BY J05.점포코드
			UNION ALL
			SELECT	J06.점포코드					AS CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		COUNT(DISTINCT J06.사원코드)	AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			--FROM	DBO.[UFN_GET_ENROLLMENT_WITH_JOINCODE_FROMTO](@FR_DAY_M06, @TO_DAY_MO6)	J06
			FROM	DBO.[F_사원_사용인코드_전체](@TO_DAY_MO6)	J06
			GROUP BY J06.점포코드
			UNION ALL
			SELECT	J07.점포코드					AS CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		COUNT(DISTINCT J07.사원코드)	AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			--FROM	DBO.[UFN_GET_ENROLLMENT_WITH_JOINCODE_FROMTO](@FR_DAY_M07, @TO_DAY_MO7)	J07
			FROM	DBO.[F_사원_사용인코드_전체](@TO_DAY_MO7)	J07
			GROUP BY J07.점포코드
			UNION ALL
			SELECT	J08.점포코드 AS CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		COUNT(DISTINCT J08.사원코드)	AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			--FROM	DBO.[UFN_GET_ENROLLMENT_WITH_JOINCODE_FROMTO](@FR_DAY_M08, @TO_DAY_MO8)	J08
			FROM	DBO.[F_사원_사용인코드_전체](@TO_DAY_MO8)	J08
			GROUP BY J08.점포코드
			UNION ALL
			SELECT	J09.점포코드 AS CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		COUNT(DISTINCT J09.사원코드)	AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			--FROM	DBO.[UFN_GET_ENROLLMENT_WITH_JOINCODE_FROMTO](@FR_DAY_M09, @TO_DAY_MO9)	J09
			FROM	DBO.[F_사원_사용인코드_전체](@TO_DAY_MO9)	J09
			GROUP BY J09.점포코드
			UNION ALL
			SELECT	J10.점포코드	AS CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		COUNT(DISTINCT J10.사원코드)	AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			--FROM	DBO.[UFN_GET_ENROLLMENT_WITH_JOINCODE_FROMTO](@FR_DAY_M10, @TO_DAY_M10)	J10
			FROM	DBO.[F_사원_사용인코드_전체](@TO_DAY_M10)	J10
			GROUP BY J10.점포코드
			UNION ALL
			SELECT	J11.점포코드 AS CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		COUNT(DISTINCT J11.사원코드)	AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			--FROM	DBO.[UFN_GET_ENROLLMENT_WITH_JOINCODE_FROMTO](@FR_DAY_M11, @TO_DAY_M11)	J11
			FROM	DBO.[F_사원_사용인코드_전체](@TO_DAY_M11)	J11
			GROUP BY J11.점포코드
			UNION ALL
			SELECT	J12.점포코드 AS CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		COUNT(DISTINCT J12.사원코드)	AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			--FROM	DBO.[UFN_GET_ENROLLMENT_WITH_JOINCODE_FROMTO](@FR_DAY_M12, @TO_DAY_M12)	J12
			FROM	DBO.[F_사원_사용인코드_전체](@TO_DAY_M12)	J12
			GROUP BY J12.점포코드
/****************************************************************************************/
--위촉
			UNION ALL
			SELECT	W01.점포코드 AS CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		COUNT(DISTINCT W01.사원코드)	AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[F_사원_사용인코드_전체_FROMTO](@FR_DAY_M01, @TO_DAY_MO1)	W01
			GROUP BY W01.점포코드
			UNION ALL
			SELECT	W02.점포코드 AS CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		COUNT(DISTINCT W02.사원코드)	AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[F_사원_사용인코드_전체_FROMTO](@FR_DAY_M02, @TO_DAY_MO2)	W02
			GROUP BY W02.점포코드
			UNION ALL
			SELECT	W03.점포코드 AS CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		COUNT(DISTINCT W03.사원코드)	AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[F_사원_사용인코드_전체_FROMTO](@FR_DAY_M03, @TO_DAY_MO3)	W03
			GROUP BY W03.점포코드
			UNION ALL
			SELECT	W04.점포코드 AS CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		COUNT(DISTINCT W04.사원코드)	AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[F_사원_사용인코드_전체_FROMTO](@FR_DAY_M04, @TO_DAY_MO4)	W04
			GROUP BY W04.점포코드
			UNION ALL
			SELECT	W05.점포코드 AS CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		COUNT(DISTINCT W05.사원코드)	AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[F_사원_사용인코드_전체_FROMTO](@FR_DAY_M05, @TO_DAY_MO5)	W05
			GROUP BY W05.점포코드
			UNION ALL
			SELECT	W06.점포코드 AS CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		COUNT(DISTINCT W06.사원코드)	AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[F_사원_사용인코드_전체_FROMTO](@FR_DAY_M06, @TO_DAY_MO6)	W06
			GROUP BY W06.점포코드
			UNION ALL
			SELECT	W07.점포코드 AS CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		COUNT(DISTINCT W07.사원코드)	AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[F_사원_사용인코드_전체_FROMTO](@FR_DAY_M07, @TO_DAY_MO7)	W07
			GROUP BY W07.점포코드
			UNION ALL
			SELECT	W08.점포코드 AS CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		COUNT(DISTINCT W08.사원코드)	AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[F_사원_사용인코드_전체_FROMTO](@FR_DAY_M08, @TO_DAY_MO8)	W08
			GROUP BY W08.점포코드
			UNION ALL
			SELECT	W09.점포코드 AS CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		COUNT(DISTINCT W09.사원코드)	AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[F_사원_사용인코드_전체_FROMTO](@FR_DAY_M09, @TO_DAY_MO9)	W09
			GROUP BY W09.점포코드
			UNION ALL
			SELECT	W10.점포코드 AS CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		COUNT(DISTINCT W10.사원코드)	AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[F_사원_사용인코드_전체_FROMTO](@FR_DAY_M10, @TO_DAY_M10)	W10
			GROUP BY W10.점포코드
			UNION ALL
			SELECT	W11.점포코드 AS CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		COUNT(DISTINCT W11.사원코드)	AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[F_사원_사용인코드_전체_FROMTO](@FR_DAY_M11, @TO_DAY_M11)	W11
			GROUP BY W11.점포코드
			UNION ALL
			SELECT	W12.점포코드  AS CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		COUNT(DISTINCT W12.사원코드)	AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[F_사원_사용인코드_전체_FROMTO](@FR_DAY_M12, @TO_DAY_M12)	W12
			GROUP BY W12.점포코드
/***		*************************************************************************************/
--유		실적 및 월납P(시작일,종료일,접수/정산)
			UNION ALL
			SELECT	N01.CD_DEPT AS CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		COUNT(DISTINCT N01.NO_EMP)	AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		SUM(N01.MONNAP_AMT)			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[UFN_GET_유실적자월납P총계_FROMTO](@FR_DAY_M01, @TO_DAY_MO1, '정산')	N01
			GROUP BY N01.CD_DEPT
			UNION ALL
			SELECT	N02.CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		COUNT(DISTINCT N02.NO_EMP)	AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		SUM(N02.MONNAP_AMT)			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[UFN_GET_유실적자월납P총계_FROMTO](@FR_DAY_M02, @TO_DAY_MO2, '정산')	N02
			GROUP BY N02.CD_DEPT
			UNION ALL
			SELECT	N03.CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		COUNT(DISTINCT N03.NO_EMP)	AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		SUM(N03.MONNAP_AMT)			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[UFN_GET_유실적자월납P총계_FROMTO](@FR_DAY_M03, @TO_DAY_MO3, '정산')	N03
			GROUP BY N03.CD_DEPT
			UNION ALL
			SELECT	N04.CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		COUNT(DISTINCT N04.NO_EMP)	AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		SUM(N04.MONNAP_AMT)			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[UFN_GET_유실적자월납P총계_FROMTO](@FR_DAY_M04, @TO_DAY_MO4, '정산')	N04
			GROUP BY N04.CD_DEPT
			UNION ALL
			SELECT	N05.CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		COUNT(DISTINCT N05.NO_EMP)	AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		SUM(N05.MONNAP_AMT)			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[UFN_GET_유실적자월납P총계_FROMTO](@FR_DAY_M05, @TO_DAY_MO5, '정산')	N05
			GROUP BY N05.CD_DEPT
			UNION ALL
			SELECT	N06.CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		COUNT(DISTINCT N06.NO_EMP)	AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		SUM(N06.MONNAP_AMT)			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[UFN_GET_유실적자월납P총계_FROMTO](@FR_DAY_M06, @TO_DAY_MO6, '정산')	N06
			GROUP BY N06.CD_DEPT
			UNION ALL
			SELECT	N07.CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		COUNT(DISTINCT N07.NO_EMP)	AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		SUM(N07.MONNAP_AMT)			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[UFN_GET_유실적자월납P총계_FROMTO](@FR_DAY_M07, @TO_DAY_MO7, '정산')	N07
			GROUP BY N07.CD_DEPT
			UNION ALL
			SELECT	N08.CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		COUNT(DISTINCT N08.NO_EMP)	AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		SUM(N08.MONNAP_AMT)			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[UFN_GET_유실적자월납P총계_FROMTO](@FR_DAY_M08, @TO_DAY_MO8, '정산')	N08
			GROUP BY N08.CD_DEPT
			UNION ALL
			SELECT	N09.CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		COUNT(DISTINCT N09.NO_EMP)	AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		SUM(N09.MONNAP_AMT)			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[UFN_GET_유실적자월납P총계_FROMTO](@FR_DAY_M09, @TO_DAY_MO9, '정산')	N09
			GROUP BY N09.CD_DEPT
			UNION ALL
			SELECT	N10.CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		COUNT(DISTINCT N10.NO_EMP)	AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		SUM(N10.MONNAP_AMT)			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[UFN_GET_유실적자월납P총계_FROMTO](@FR_DAY_M10, @TO_DAY_M10, '정산')	N10
			GROUP BY N10.CD_DEPT
			UNION ALL
			SELECT	N11.CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		COUNT(DISTINCT N11.NO_EMP)	AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		SUM(N11.MONNAP_AMT)			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			--FROM	DBO.[UFN_GET_유실적자월납P총계_FROMTO](@FR_DAY_M11, @TO_DAY_M11, 'S')	N11
			FROM	DBO.[UFN_GET_유실적자월납P총계_FROMTO](@FR_DAY_M11, @TO_DAY_M11, '')	N11
			GROUP BY N11.CD_DEPT
			UNION ALL
			SELECT	N12.CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		COUNT(DISTINCT N12.NO_EMP)	AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		SUM(N12.MONNAP_AMT)			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[UFN_GET_유실적자월납P총계_FROMTO](@FR_DAY_M12, @TO_DAY_M12, '정산')	N12
			GROUP BY N12.CD_DEPT
/****************************************************************************************/
--지사산출 수수료
			UNION ALL
			SELECT	S01.CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		SUM(S01.PAY_AMOUNT)			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[UFN_GET_지사산출수수료_FROMTO](@FR_DAY_M01, @TO_DAY_MO1)	S01
			GROUP BY S01.CD_DEPT
			UNION ALL
			SELECT	S02.CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		SUM(S02.PAY_AMOUNT)			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[UFN_GET_지사산출수수료_FROMTO](@FR_DAY_M02, @TO_DAY_MO2)	S02
			GROUP BY S02.CD_DEPT
			UNION ALL
			SELECT	S03.CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		SUM(S03.PAY_AMOUNT)			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[UFN_GET_지사산출수수료_FROMTO](@FR_DAY_M03, @TO_DAY_MO3)	S03
			GROUP BY S03.CD_DEPT
			UNION ALL
			SELECT	S04.CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		SUM(S04.PAY_AMOUNT)			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[UFN_GET_지사산출수수료_FROMTO](@FR_DAY_M04, @TO_DAY_MO4)	S04
			GROUP BY S04.CD_DEPT
			UNION ALL
			SELECT	S05.CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		SUM(S05.PAY_AMOUNT)			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[UFN_GET_지사산출수수료_FROMTO](@FR_DAY_M05, @TO_DAY_MO5)	S05
			GROUP BY S05.CD_DEPT
			UNION ALL
			SELECT	S06.CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		SUM(S06.PAY_AMOUNT)			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[UFN_GET_지사산출수수료_FROMTO](@FR_DAY_M06, @TO_DAY_MO6)	S06
			GROUP BY S06.CD_DEPT
			UNION ALL
			SELECT	S07.CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		SUM(S07.PAY_AMOUNT)			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[UFN_GET_지사산출수수료_FROMTO](@FR_DAY_M07, @TO_DAY_MO7)	S07
			GROUP BY S07.CD_DEPT
			UNION ALL
			SELECT	S08.CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		SUM(S08.PAY_AMOUNT)			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[UFN_GET_지사산출수수료_FROMTO](@FR_DAY_M08, @TO_DAY_MO8)	S08
			GROUP BY S08.CD_DEPT
			UNION ALL
			SELECT	S09.CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		SUM(S09.PAY_AMOUNT)			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[UFN_GET_지사산출수수료_FROMTO](@FR_DAY_M09, @TO_DAY_MO9)	S09
			GROUP BY S09.CD_DEPT
			UNION ALL
			SELECT	S10.CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		SUM(S10.PAY_AMOUNT)			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[UFN_GET_지사산출수수료_FROMTO](@FR_DAY_M10, @TO_DAY_M10)	S10
			GROUP BY S10.CD_DEPT
			UNION ALL
			SELECT	S11.CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		SUM(S11.PAY_AMOUNT)			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[UFN_GET_지사산출수수료_FROMTO](@FR_DAY_M11, @TO_DAY_M11)	S11
			GROUP BY S11.CD_DEPT
			UNION ALL
			SELECT	S12.CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		SUM(S12.PAY_AMOUNT)			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[UFN_GET_지사산출수수료_FROMTO](@FR_DAY_M12, @TO_DAY_M12)	S12
			GROUP BY S12.CD_DEPT
/***		*************************************************************************************/
--연		체기준 13회차 모집고/유지고
			UNION ALL
			SELECT	R01.CD_BRANCH	AS CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		ISNULL(SUM(R01.MOJI000_AMT), 0)		AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		ISNULL(SUM(R01.YUJI000_AMT), 0)		AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[UFN_GET_CONTRACTCONTINUERATE_FROMTO](LEFT(@FR_DAY_M01, 6), 13, 13, 'B', 'A')	R01
			GROUP BY R01.CD_BRANCH
			UNION ALL
			SELECT	R02.CD_BRANCH	AS CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		ISNULL(SUM(R02.MOJI000_AMT), 0)		AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		ISNULL(SUM(R02.YUJI000_AMT), 0)		AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[UFN_GET_CONTRACTCONTINUERATE_FROMTO](LEFT(@FR_DAY_M02, 6), 13, 13, 'B', 'A')	R02
			GROUP BY R02.CD_BRANCH
			UNION ALL
			SELECT	R03.CD_BRANCH	AS CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		ISNULL(SUM(R03.MOJI000_AMT), 0)		AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		ISNULL(SUM(R03.YUJI000_AMT), 0)		AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[UFN_GET_CONTRACTCONTINUERATE_FROMTO](LEFT(@FR_DAY_M03, 6), 13, 13, 'B', 'A')	R03
			GROUP BY R03.CD_BRANCH
			UNION ALL
			SELECT	R04.CD_BRANCH	AS CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		ISNULL(SUM(R04.MOJI000_AMT), 0)		AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		ISNULL(SUM(R04.YUJI000_AMT), 0)		AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[UFN_GET_CONTRACTCONTINUERATE_FROMTO](LEFT(@FR_DAY_M04, 6), 13, 13, 'B', 'A')	R04
			GROUP BY R04.CD_BRANCH
			UNION ALL
			SELECT	R05.CD_BRANCH	AS CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		ISNULL(SUM(R05.MOJI000_AMT), 0)		AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		ISNULL(SUM(R05.YUJI000_AMT), 0)		AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[UFN_GET_CONTRACTCONTINUERATE_FROMTO](LEFT(@FR_DAY_M05, 6), 13, 13, 'B', 'A')	R05
			GROUP BY R05.CD_BRANCH
			UNION ALL
			SELECT	R06.CD_BRANCH	AS CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		ISNULL(SUM(R06.MOJI000_AMT), 0)		AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		ISNULL(SUM(R06.YUJI000_AMT), 0)		AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[UFN_GET_CONTRACTCONTINUERATE_FROMTO](LEFT(@FR_DAY_M06, 6), 13, 13, 'B', 'A')	R06
			GROUP BY R06.CD_BRANCH
			UNION ALL
			SELECT	R07.CD_BRANCH	AS CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		ISNULL(SUM(R07.MOJI000_AMT), 0)		AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		ISNULL(SUM(R07.YUJI000_AMT), 0)		AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[UFN_GET_CONTRACTCONTINUERATE_FROMTO](LEFT(@FR_DAY_M07, 6), 13, 13, 'B', 'A')	R07
			GROUP BY R07.CD_BRANCH
			UNION ALL
			SELECT	R08.CD_BRANCH	AS CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		ISNULL(SUM(R08.MOJI000_AMT), 0)		AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		ISNULL(SUM(R08.YUJI000_AMT), 0)		AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[UFN_GET_CONTRACTCONTINUERATE_FROMTO](LEFT(@FR_DAY_M08, 6), 13, 13, 'B', 'A')	R08
			GROUP BY R08.CD_BRANCH
			UNION ALL
			SELECT	R09.CD_BRANCH	AS CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		ISNULL(SUM(R09.MOJI000_AMT), 0)		AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		ISNULL(SUM(R09.YUJI000_AMT), 0)		AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[UFN_GET_CONTRACTCONTINUERATE_FROMTO](LEFT(@FR_DAY_M09, 6), 13, 13, 'B', 'A')	R09
			GROUP BY R09.CD_BRANCH
			UNION ALL
			SELECT	R10.CD_BRANCH	AS CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		ISNULL(SUM(R10.MOJI000_AMT), 0)		AS MOJI_M10
			,		0			AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		ISNULL(SUM(R10.YUJI000_AMT), 0)		AS YUJI_M10
			,		0			AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[UFN_GET_CONTRACTCONTINUERATE_FROMTO](LEFT(@FR_DAY_M10, 6), 13, 13, 'B', 'A')	R10
			GROUP BY R10.CD_BRANCH
			UNION ALL
			SELECT	R11.CD_BRANCH	AS CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		ISNULL(SUM(R11.MOJI000_AMT), 0)		AS MOJI_M11
			,		0			AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		ISNULL(SUM(R11.YUJI000_AMT), 0)		AS YUJI_M11
			,		0			AS YUJI_M12

			FROM	DBO.[UFN_GET_CONTRACTCONTINUERATE_FROMTO](LEFT(@FR_DAY_M11, 6), 13, 13, 'B', 'A')	R11
			GROUP BY R11.CD_BRANCH
			UNION ALL
			SELECT	R12.CD_BRANCH	AS CD_DEPT
			--재적
			,		0			AS JCOUNT_M01
			,		0			AS JCOUNT_M02
			,		0			AS JCOUNT_M03
			,		0			AS JCOUNT_M04
			,		0			AS JCOUNT_M05
			,		0			AS JCOUNT_M06
			,		0			AS JCOUNT_M07
			,		0			AS JCOUNT_M08
			,		0			AS JCOUNT_M09
			,		0			AS JCOUNT_M10
			,		0			AS JCOUNT_M11
			,		0			AS JCOUNT_M12
			--위촉
			,		0			AS WCOUNT_M01
			,		0			AS WCOUNT_M02
			,		0			AS WCOUNT_M03
			,		0			AS WCOUNT_M04
			,		0			AS WCOUNT_M05
			,		0			AS WCOUNT_M06
			,		0			AS WCOUNT_M07
			,		0			AS WCOUNT_M08
			,		0			AS WCOUNT_M09
			,		0			AS WCOUNT_M10
			,		0			AS WCOUNT_M11
			,		0			AS WCOUNT_M12
			--유실적
			,		0			AS UCOUNT_M01
			,		0			AS UCOUNT_M02
			,		0			AS UCOUNT_M03
			,		0			AS UCOUNT_M04
			,		0			AS UCOUNT_M05
			,		0			AS UCOUNT_M06
			,		0			AS UCOUNT_M07
			,		0			AS UCOUNT_M08
			,		0			AS UCOUNT_M09
			,		0			AS UCOUNT_M10
			,		0			AS UCOUNT_M11
			,		0			AS UCOUNT_M12
			--월납P
			,		0			AS MNAPP_M01
			,		0			AS MNAPP_M02
			,		0			AS MNAPP_M03
			,		0			AS MNAPP_M04
			,		0			AS MNAPP_M05
			,		0			AS MNAPP_M06
			,		0			AS MNAPP_M07
			,		0			AS MNAPP_M08
			,		0			AS MNAPP_M09
			,		0			AS MNAPP_M10
			,		0			AS MNAPP_M11
			,		0			AS MNAPP_M12
			--수수료
			,		0			AS PREM_M01
			,		0			AS PREM_M02
			,		0			AS PREM_M03
			,		0			AS PREM_M04
			,		0			AS PREM_M05
			,		0			AS PREM_M06
			,		0			AS PREM_M07
			,		0			AS PREM_M08
			,		0			AS PREM_M09
			,		0			AS PREM_M10
			,		0			AS PREM_M11
			,		0			AS PREM_M12
			--모집고
			,		0			AS MOJI_M01
			,		0			AS MOJI_M02
			,		0			AS MOJI_M03
			,		0			AS MOJI_M04
			,		0			AS MOJI_M05
			,		0			AS MOJI_M06
			,		0			AS MOJI_M07
			,		0			AS MOJI_M08
			,		0			AS MOJI_M09
			,		0			AS MOJI_M10
			,		0			AS MOJI_M11
			,		ISNULL(SUM(R12.MOJI000_AMT), 0)		AS MOJI_M12
			--유지고
			,		0			AS YUJI_M01
			,		0			AS YUJI_M02
			,		0			AS YUJI_M03
			,		0			AS YUJI_M04
			,		0			AS YUJI_M05
			,		0			AS YUJI_M06
			,		0			AS YUJI_M07
			,		0			AS YUJI_M08
			,		0			AS YUJI_M09
			,		0			AS YUJI_M10
			,		0			AS YUJI_M11
			,		ISNULL(SUM(R12.YUJI000_AMT), 0)		AS YUJI_M12

			FROM	DBO.[UFN_GET_CONTRACTCONTINUERATE_FROMTO](LEFT(@FR_DAY_M12, 6), 13, 13, 'B', 'A')	R12
			GROUP BY R12.CD_BRANCH
	)DD

 
 
	INSERT INTO BR_BRANCH_YEAR_NOTACCOUNT
	(	ACCYYYY
	--,	CD_REGION
	--,	CD_DIVISION
	,	CD_BRANCH
	--1월 재적/위촉/유실적/월납P/수수료/모집고/유지고
	,	JCOUNT_M01
	,	WCOUNT_M01
	,	UCOUNT_M01
	,	MNAPP_M01
	,	PREM_M01
	,	MOJI_M01
	,	YUJI_M01
	--2월 재적/위촉/유실적/월납P/수수료/모집고/유지고
	,	JCOUNT_M02
	,	WCOUNT_M02
	,	UCOUNT_M02
	,	MNAPP_M02
	,	PREM_M02
	,	MOJI_M02
	,	YUJI_M02
	--3월 재적/위촉/유실적/월납P/수수료/모집고/유지고
	,	JCOUNT_M03
	,	WCOUNT_M03
	,	UCOUNT_M03
	,	MNAPP_M03
	,	PREM_M03
	,	MOJI_M03
	,	YUJI_M03
	--4월 재적/위촉/유실적/월납P/수수료/모집고/유지고
	,	JCOUNT_M04
	,	WCOUNT_M04
	,	UCOUNT_M04
	,	MNAPP_M04
	,	PREM_M04
	,	MOJI_M04
	,	YUJI_M04
	--5월 재적/위촉/유실적/월납P/수수료/모집고/유지고
	,	JCOUNT_M05
	,	WCOUNT_M05
	,	UCOUNT_M05
	,	MNAPP_M05
	,	PREM_M05
	,	MOJI_M05
	,	YUJI_M05
	--6월 재적/위촉/유실적/월납P/수수료/모집고/유지고
	,	JCOUNT_M06
	,	WCOUNT_M06
	,	UCOUNT_M06
	,	MNAPP_M06
	,	PREM_M06
	,	MOJI_M06
	,	YUJI_M06
	--7월 재적/위촉/유실적/월납P/수수료/모집고/유지고
	,	JCOUNT_M07
	,	WCOUNT_M07
	,	UCOUNT_M07
	,	MNAPP_M07
	,	PREM_M07
	,	MOJI_M07
	,	YUJI_M07
	--8월 재적/위촉/유실적/월납P/수수료/모집고/유지고
	,	JCOUNT_M08
	,	WCOUNT_M08
	,	UCOUNT_M08
	,	MNAPP_M08
	,	PREM_M08
	,	MOJI_M08
	,	YUJI_M08
	--9월 재적/위촉/유실적/월납P/수수료/모집고/유지고
	,	JCOUNT_M09
	,	WCOUNT_M09
	,	UCOUNT_M09
	,	MNAPP_M09
	,	PREM_M09
	,	MOJI_M09
	,	YUJI_M09
	--10월 재적/위촉/유실적/월납P/수수료/모집고/유지고
	,	JCOUNT_M10
	,	WCOUNT_M10
	,	UCOUNT_M10
	,	MNAPP_M10
	,	PREM_M10
	,	MOJI_M10
	,	YUJI_M10
	--11월 재적/위촉/유실적/월납P/수수료/모집고/유지고
	,	JCOUNT_M11
	,	WCOUNT_M11
	,	UCOUNT_M11
	,	MNAPP_M11
	,	PREM_M11
	,	MOJI_M11
	,	YUJI_M11
	--12월 재적/위촉/유실적/월납P/수수료/모집고/유지고
	,	JCOUNT_M12
	,	WCOUNT_M12
	,	UCOUNT_M12
	,	MNAPP_M12
	,	PREM_M12
	,	MOJI_M12
	,	YUJI_M12

	,	NO_REGIST
	,	DT_REGIST
	,	NO_MODIFY
	,	DT_MODIFY
	)
	SELECT	@BASE_YEAR
	--,		A.CD_REGION
	--,		A.CD_DIVISION
	,		A.CD_BRANCH
	--1월 재적/위촉/유실적/월납P/수수료/모집고/유지고
	,		A.JCOUNT_M01
	,		A.WCOUNT_M01
	,		A.UCOUNT_M01
	,		A.MNAPP_M01
	,		A.PREM_M01
	,		A.MOJI_M01
	,		A.YUJI_M01
	--2월 재적/위촉/유실적/월납P/수수료/모집고/유지고
	,		A.JCOUNT_M02
	,		A.WCOUNT_M02
	,		A.UCOUNT_M02
	,		A.MNAPP_M02
	,		A.PREM_M02
	,		A.MOJI_M02
	,		A.YUJI_M02
	--3월 재적/위촉/유실적/월납P/수수료/모집고/유지고
	,		A.JCOUNT_M03
	,		A.WCOUNT_M03
	,		A.UCOUNT_M03
	,		A.MNAPP_M03
	,		A.PREM_M03
	,		A.MOJI_M03
	,		A.YUJI_M03
	--4월 재적/위촉/유실적/월납P/수수료/모집고/유지고
	,		A.JCOUNT_M04
	,		A.WCOUNT_M04
	,		A.UCOUNT_M04
	,		A.MNAPP_M04
	,		A.PREM_M04
	,		A.MOJI_M04
	,		A.YUJI_M04
	--5월 재적/위촉/유실적/월납P/수수료/모집고/유지고
	,		A.JCOUNT_M05
	,		A.WCOUNT_M05
	,		A.UCOUNT_M05
	,		A.MNAPP_M05
	,		A.PREM_M05
	,		A.MOJI_M05
	,		A.YUJI_M05
	--6월 재적/위촉/유실적/월납P/수수료/모집고/유지고
	,		A.JCOUNT_M06
	,		A.WCOUNT_M06
	,		A.UCOUNT_M06
	,		A.MNAPP_M06
	,		A.PREM_M06
	,		A.MOJI_M06
	,		A.YUJI_M06
	--7월 재적/위촉/유실적/월납P/수수료/모집고/유지고
	,		A.JCOUNT_M07
	,		A.WCOUNT_M07
	,		A.UCOUNT_M07
	,		A.MNAPP_M07
	,		A.PREM_M07
	,		A.MOJI_M07
	,		A.YUJI_M07
	--8월 재적/위촉/유실적/월납P/수수료/모집고/유지고
	,		A.JCOUNT_M08
	,		A.WCOUNT_M08
	,		A.UCOUNT_M08
	,		A.MNAPP_M08
	,		A.PREM_M08
	,		A.MOJI_M08
	,		A.YUJI_M08
	--9월 재적/위촉/유실적/월납P/수수료/모집고/유지고
	,		A.JCOUNT_M09
	,		A.WCOUNT_M09
	,		A.UCOUNT_M09
	,		A.MNAPP_M09
	,		A.PREM_M09
	,		A.MOJI_M09
	,		A.YUJI_M09
	--10월 재적/위촉/유실적/월납P/수수료/모집고/유지고
	,		A.JCOUNT_M10
	,		A.WCOUNT_M10
	,		A.UCOUNT_M10
	,		A.MNAPP_M10
	,		A.PREM_M10
	,		A.MOJI_M10
	,		A.YUJI_M10
	--11월 재적/위촉/유실적/월납P/수수료/모집고/유지고
	,		A.JCOUNT_M11
	,		A.WCOUNT_M11
	,		A.UCOUNT_M11
	,		A.MNAPP_M11
	,		A.PREM_M11
	,		A.MOJI_M11
	,		A.YUJI_M11
	--12월 재적/위촉/유실적/월납P/수수료/모집고/유지고
	,		A.JCOUNT_M12
	,		A.WCOUNT_M12
	,		A.UCOUNT_M12
	,		A.MNAPP_M12
	,		A.PREM_M12
	,		A.MOJI_M12
	,		A.YUJI_M12

	,		@NO_REGIST
	,		GETDATE()
	,		@NO_REGIST
	,		GETDATE()

	FROM	(
			SELECT	--CD_REGION		=	RG.CD_DEPT
		--	,		CD_DIVISION		=	DV.CD_DEPT
					CD_BRANCH		=	BR.점포코드

			--1월 재적/위촉/유실적/월납P/수수료/모집고/유지고
			,		JCOUNT_M01		=	ISNULL(SUM(CT.JCOUNT_M01), 0)
			,		WCOUNT_M01		=	ISNULL(SUM(CT.WCOUNT_M01), 0)
			,		UCOUNT_M01		=	ISNULL(SUM(CT.UCOUNT_M01), 0)
			,		MNAPP_M01		=	ISNULL(SUM(CT.MNAPP_M01), 0)
			,		PREM_M01		=	ISNULL(SUM(CT.PREM_M01), 0)
			,		MOJI_M01		=	ISNULL(SUM(CT.MOJI_M01), 0)
			,		YUJI_M01		=	ISNULL(SUM(CT.YUJI_M01), 0)
			--2월 재적/위촉/유실적/월납P/수수료/모집고/유지고
			,		JCOUNT_M02		=	ISNULL(SUM(CT.JCOUNT_M02), 0)
			,		WCOUNT_M02		=	ISNULL(SUM(CT.WCOUNT_M02), 0)
			,		UCOUNT_M02		=	ISNULL(SUM(CT.UCOUNT_M02), 0)
			,		MNAPP_M02		=	ISNULL(SUM(CT.MNAPP_M02), 0)
			,		PREM_M02		=	ISNULL(SUM(CT.PREM_M02), 0)
			,		MOJI_M02		=	ISNULL(SUM(CT.MOJI_M02), 0)
			,		YUJI_M02		=	ISNULL(SUM(CT.YUJI_M02), 0)
			--3월 재적/위촉/유실적/월납P/수수료/모집고/유지고
			,		JCOUNT_M03		=	ISNULL(SUM(CT.JCOUNT_M03), 0)
			,		WCOUNT_M03		=	ISNULL(SUM(CT.WCOUNT_M03), 0)
			,		UCOUNT_M03		=	ISNULL(SUM(CT.UCOUNT_M03), 0)
			,		MNAPP_M03		=	ISNULL(SUM(CT.MNAPP_M03), 0)
			,		PREM_M03		=	ISNULL(SUM(CT.PREM_M03), 0)
			,		MOJI_M03		=	ISNULL(SUM(CT.MOJI_M03), 0)
			,		YUJI_M03		=	ISNULL(SUM(CT.YUJI_M03), 0)
			--4월 재적/위촉/유실적/월납P/수수료/모집고/유지고
			,		JCOUNT_M04		=	ISNULL(SUM(CT.JCOUNT_M04), 0)
			,		WCOUNT_M04		=	ISNULL(SUM(CT.WCOUNT_M04), 0)
			,		UCOUNT_M04		=	ISNULL(SUM(CT.UCOUNT_M04), 0)
			,		MNAPP_M04		=	ISNULL(SUM(CT.MNAPP_M04), 0)
			,		PREM_M04		=	ISNULL(SUM(CT.PREM_M04), 0)
			,		MOJI_M04		=	ISNULL(SUM(CT.MOJI_M04), 0)
			,		YUJI_M04		=	ISNULL(SUM(CT.YUJI_M04), 0)
			--5월 재적/위촉/유실적/월납P/수수료/모집고/유지고
			,		JCOUNT_M05		=	ISNULL(SUM(CT.JCOUNT_M05), 0)
			,		WCOUNT_M05		=	ISNULL(SUM(CT.WCOUNT_M05), 0)
			,		UCOUNT_M05		=	ISNULL(SUM(CT.UCOUNT_M05), 0)
			,		MNAPP_M05		=	ISNULL(SUM(CT.MNAPP_M05), 0)
			,		PREM_M05		=	ISNULL(SUM(CT.PREM_M05), 0)
			,		MOJI_M05		=	ISNULL(SUM(CT.MOJI_M05), 0)
			,		YUJI_M05		=	ISNULL(SUM(CT.YUJI_M05), 0)
			--6월 재적/위촉/유실적/월납P/수수료/모집고/유지고
			,		JCOUNT_M06		=	ISNULL(SUM(CT.JCOUNT_M06), 0)
			,		WCOUNT_M06		=	ISNULL(SUM(CT.WCOUNT_M06), 0)
			,		UCOUNT_M06		=	ISNULL(SUM(CT.UCOUNT_M06), 0)
			,		MNAPP_M06		=	ISNULL(SUM(CT.MNAPP_M06), 0)
			,		PREM_M06		=	ISNULL(SUM(CT.PREM_M06), 0)
			,		MOJI_M06		=	ISNULL(SUM(CT.MOJI_M06), 0)
			,		YUJI_M06		=	ISNULL(SUM(CT.YUJI_M06), 0)
			--7월 재적/위촉/유실적/월납P/수수료/모집고/유지고
			,		JCOUNT_M07		=	ISNULL(SUM(CT.JCOUNT_M07), 0)
			,		WCOUNT_M07		=	ISNULL(SUM(CT.WCOUNT_M07), 0)
			,		UCOUNT_M07		=	ISNULL(SUM(CT.UCOUNT_M07), 0)
			,		MNAPP_M07		=	ISNULL(SUM(CT.MNAPP_M07), 0)
			,		PREM_M07		=	ISNULL(SUM(CT.PREM_M07), 0)
			,		MOJI_M07		=	ISNULL(SUM(CT.MOJI_M07), 0)
			,		YUJI_M07		=	ISNULL(SUM(CT.YUJI_M07), 0)
			--8월 재적/위촉/유실적/월납P/수수료/모집고/유지고
			,		JCOUNT_M08		=	ISNULL(SUM(CT.JCOUNT_M08), 0)
			,		WCOUNT_M08		=	ISNULL(SUM(CT.WCOUNT_M08), 0)
			,		UCOUNT_M08		=	ISNULL(SUM(CT.UCOUNT_M08), 0)
			,		MNAPP_M08		=	ISNULL(SUM(CT.MNAPP_M08), 0)
			,		PREM_M08		=	ISNULL(SUM(CT.PREM_M08), 0)
			,		MOJI_M08		=	ISNULL(SUM(CT.MOJI_M08), 0)
			,		YUJI_M08		=	ISNULL(SUM(CT.YUJI_M08), 0)
			--9월 재적/위촉/유실적/월납P/수수료/모집고/유지고
			,		JCOUNT_M09		=	ISNULL(SUM(CT.JCOUNT_M09), 0)
			,		WCOUNT_M09		=	ISNULL(SUM(CT.WCOUNT_M09), 0)
			,		UCOUNT_M09		=	ISNULL(SUM(CT.UCOUNT_M09), 0)
			,		MNAPP_M09		=	ISNULL(SUM(CT.MNAPP_M09), 0)
			,		PREM_M09		=	ISNULL(SUM(CT.PREM_M09), 0)
			,		MOJI_M09		=	ISNULL(SUM(CT.MOJI_M09), 0)
			,		YUJI_M09		=	ISNULL(SUM(CT.YUJI_M09), 0)
			--10월 재적/위촉/유실적/월납P/수수료/모집고/유지고
			,		JCOUNT_M10		=	ISNULL(SUM(CT.JCOUNT_M10), 0)
			,		WCOUNT_M10		=	ISNULL(SUM(CT.WCOUNT_M10), 0)
			,		UCOUNT_M10		=	ISNULL(SUM(CT.UCOUNT_M10), 0)
			,		MNAPP_M10		=	ISNULL(SUM(CT.MNAPP_M10), 0)
			,		PREM_M10		=	ISNULL(SUM(CT.PREM_M10), 0)
			,		MOJI_M10		=	ISNULL(SUM(CT.MOJI_M10), 0)
			,		YUJI_M10		=	ISNULL(SUM(CT.YUJI_M10), 0)
			--11월 재적/위촉/유실적/월납P/수수료/모집고/유지고
			,		JCOUNT_M11		=	ISNULL(SUM(CT.JCOUNT_M11), 0)
			,		WCOUNT_M11		=	ISNULL(SUM(CT.WCOUNT_M11), 0)
			,		UCOUNT_M11		=	ISNULL(SUM(CT.UCOUNT_M11), 0)
			,		MNAPP_M11		=	ISNULL(SUM(CT.MNAPP_M11), 0)
			,		PREM_M11		=	ISNULL(SUM(CT.PREM_M11), 0)
			,		MOJI_M11		=	ISNULL(SUM(CT.MOJI_M11), 0)
			,		YUJI_M11		=	ISNULL(SUM(CT.YUJI_M11), 0)
			--12월 재적/위촉/유실적/월납P/수수료/모집고/유지고
			,		JCOUNT_M12		=	ISNULL(SUM(CT.JCOUNT_M12), 0)
			,		WCOUNT_M12		=	ISNULL(SUM(CT.WCOUNT_M12), 0)
			,		UCOUNT_M12		=	ISNULL(SUM(CT.UCOUNT_M12), 0)
			,		MNAPP_M12		=	ISNULL(SUM(CT.MNAPP_M12), 0)
			,		PREM_M12		=	ISNULL(SUM(CT.PREM_M12), 0)
			,		MOJI_M12		=	ISNULL(SUM(CT.MOJI_M12), 0)
			,		YUJI_M12		=	ISNULL(SUM(CT.YUJI_M12), 0)

			FROM	#TEMP_임시자료							CT
					LEFT OUTER JOIN 점포마스터					BR	ON	CT.CD_DEPT = BR.점포코드
					 
			WHERE	1=1
			--AND		LEFT(CT.CD_DEPT, 4) NOT IN ('A000','A001','A002','A003','A901','A902','A903')
			GROUP BY BR.점포코드 
			) A

	WHERE	A.CD_BRANCH IS NOT NULL
	;




END

