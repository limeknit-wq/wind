-- =============================================
-- Author:		S.H.J
-- Create date: 2016.04.14
-- Description: FP수수료 산출(본사)	- 정산대상
-- Modified detail : 2016.12.14 BSPARK 시점별 조직 정보로 가져오게 변경
--					 2017.03.09 FI_FP_ACCOUNT 에서 사원마스터 로 변경

--	drop PROCEDURE P_FPInComeCalcPgm_FP수수료산출_정산대상_조회
-- =============================================
CREATE PROCEDURE [dbo].[P_FPInComeCalcPgm_FP수수료산출_정산대상_조회]
@CD_DEPT		AS	NVARCHAR(10)	
,@업적년월		AS	NVARCHAR(6)


--,@NO_REGIST		AS	NVARCHAR(10)	--사용자

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT	@업적년월					AS 업적년월
			, AA.사원코드, AA.사원명, AA.점포코드, AA.점포명
			, '0'						AS 데이터변경상태	-- 0:F, 1:T
			, ISNULL(BB.YN_CLOSE, 'T')	AS 마감여부			

	FROM	(
			SELECT	A.사원코드, A.사원명, A.점포코드, B.점포명
			
			FROM	사원마스터		(nolock) HU
					LEFT OUTER JOIN 사원점포변경이력_시점별V	A	ON A.사원코드 <> 'ADMIN'	AND		@업적년월 BETWEEN A.시작년월 AND A.종료년월 AND HU.사원코드 = A.사원코드
					INNER JOIN F_ORG_TopDown_과거시점조직연동(@CD_DEPT, @업적년월)	B	ON A.점포코드 = B.점포코드
					--LEFT OUTER JOIN 사원마스터 (nolock) C ON A.사원코드 = C.사원코드
					LEFT OUTER JOIN SY_SYSUSER HU1(nolock) on HU.사원코드 = HU1.NO_EMP and HU1.yn_one ='T' -- 시스템권한..,대표권한 = 'T'
					
			
			WHERE	1=1
			AND HU.정산대상 = 'T'
			AND ISNULL(HU1.CD_AUTHORITY,'') NOT IN ('99008','99002')		--2017.03.13
			--AND HU.ACCTARGETYN = 'T'
			--AND		C.정산대상 = 'T'
			

			)AA		LEFT OUTER JOIN	FAV5_ACCOUNT_CLOSE BB	ON	BB.ACCYYMM = @업적년월 AND AA.점포코드 = BB.CD_BRANCH

END

