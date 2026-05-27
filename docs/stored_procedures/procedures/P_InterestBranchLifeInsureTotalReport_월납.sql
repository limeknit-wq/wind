

CREATE PROC [dbo].[P_InterestBranchLifeInsureTotalReport_월납]
/*========================================================*/
-- 작성일   :   2016.07.04
-- 작성자   :   OH.J.S
-- 설명     :   관심점포총괄 - 조회(점포 종신군 업적 월납 합계 500만원 이상 점포 종신전건)
-- 변경이력 :	
-- EXEC USP_InterestBranchLifeInsureTotalReport_Sel03 '','',''		,'20150701','20150731'		,''
-- EXEC P_InterestBranchLifeInsureTotalReport_월납 '','','','20160630'
-- SELECT J1.* FROM	DBO.[UFN_GET_ENROLLMENT_WITH_JOINCODE_ALL]('20150731')  J1 WHERE J1.NO_EMP = '203280'
/*========================================================*/
 @점포코드				AS	NVARCHAR(10)
 --@CD_REGION             AS  NVARCHAR(10)
--,@CD_DIVISION           AS  NVARCHAR(10)
--,@CD_BRANCH             AS  NVARCHAR(10)
,@사원코드				AS  NVARCHAR(10)
,@점포유형				AS  NVARCHAR(10)
,@계약년월				AS	NVARCHAR(6)

--,@RECEIVE_STS			AS	NVARCHAR(10)
AS

DECLARE	@ROW_LEVEL		AS	NVARCHAR(1)
;

BEGIN
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;

		DECLARE @본부코드 NVARCHAR(10)	=	''
		DECLARE @지사코드 NVARCHAR(10)	=	''
		DECLARE @지점코드 NVARCHAR(10)	=	''
		DECLARE @점포레벨 NVARCHAR(1)	=	''


		SELECT @점포레벨 = 점포레벨 FROM 점포마스터 WHERE 점포코드 = @점포코드

		IF @점포레벨 = '2'
			BEGIN
				SET @본부코드 = @점포코드
				SET @지사코드 = ''
				SET @지점코드 = ''
			END
		ELSE IF @점포레벨 = '4'
			BEGIN
				SELECT @본부코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @점포코드
				SET @지사코드 = @점포코드
				SET @지점코드 = ''
			END
		ELSE IF @점포레벨 = '5'
			BEGIN
				SELECT @지사코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @점포코드
				SELECT @본부코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @지사코드
				SET @지점코드 = @점포코드
			END


    --장기보험		select * from 계약_장기신계약업로드 where 증권번호 = 'LA20164522913000'
    SELECT  NR.본부 			AS 본부코드
	,		NR.본부명			AS 본부명
	,		NR.지사			    AS 지사코드
	,		NR.지사명			AS 지사명
	,		NR.지점			    AS 지점코드
	,		NR.지점명			AS 지점명
    ,       NR.모집인사원코드	--AS NO_EMP
	,		NR.모집인사원명     as 사원명		 
	,		NR.보험사코드
	,		S1.NM_CODE			AS 보험사명
	,		NR.증권번호

	,		NR.원보험료
	,		NR.월납P

	,		OC.납입주기
	,		OC.보종코드
	,		S2.NM_CODE			AS 보종명
	,		OC.계약일자
	,		OC.계약자명
	,		OC.상품명

	,       OC.최종납입월도    AS 최종월도
	,       OC.최종납입회차    AS 납입회차
	,       OC.최종납입일      AS 납입일자
    FROM    계약_장기신계약업로드_시점별조직V		NR(NOLOCK)  --WITH(NOLOCK INDEX=IX_IS_NEWRECEIPTION_DATA1)
            LEFT OUTER JOIN 계약마스터				OC(NOLOCK)  ON  NR.보험사코드 = OC.보험사코드 AND NR.증권번호 = OC.증권번호

			--LEFT OUTER JOIN 사원마스터				HU(NOLOCK)  ON  OC.관리사원코드 = HU.사원코드
			--LEFT OUTER JOIN OG_BRANCH_TEAMGROUP     TG  ON  NR.BR_TEAMCODE_M = TG.BR_TEAMCODE

			LEFT OUTER JOIN 점포마스터				BR(NOLOCK)  ON  NR.지점 = BR.점포코드
			--LEFT OUTER JOIN 점포마스터				DV(NOLOCK)  ON  BR.직상점포코드 = DV.점포코드
			--LEFT OUTER JOIN 점포마스터				RG(NOLOCK)  ON  DV.직상점포코드 = RG.점포코드
			--LEFT OUTER JOIN IS_ACCCOMPANY			AC	ON	BR.CD_DEPT = AC.CD_DEPT			select * from 점포마스터 where 점포코드 = '0000000242' select * from 사원마스터 where 사원코드 = '203159'

			LEFT OUTER JOIN SY_HRCODE				S1(NOLOCK)	ON	S1.CL_CODE = 'IS01' AND NR.보험사코드 = S1.CD_CODE
			LEFT OUTER JOIN SY_HRCODE				S2(NOLOCK)	ON	S2.CL_CODE = 'IS22' AND OC.보종코드 = S2.CD_CODE
	INNER JOIN (
                --장기보험
                SELECT  CD_BRANCH_M =   NR.지점
                FROM    계약_장기신계약업로드_시점별조직V               NR(NOLOCK)  --WITH(NOLOCK INDEX=IX_IS_NEWRECEIPTION_DATA1)
                        LEFT OUTER JOIN 계약마스터			OC(NOLOCK) ON  NR.보험사코드 = OC.보험사코드 AND NR.증권번호 = OC.증권번호
						--LEFT OUTER JOIN 사원마스터			HU(NOLOCK)  ON  NR.모집인사원코드 = HU.사원코드
						--LEFT OUTER JOIN 점포마스터			BR(NOLOCK)  ON  HU.점포코드 = BR.점포코드

                WHERE   1=1 --NR.CON_COMPANY = 'AAKG'
						AND		LEFT(NR.계약일자, 6) = @계약년월
						--생보 종신
						AND     LEFT(NR.보험사코드, 4) = 'ISR1'
						AND		OC.납입주기 = '월납'
						AND		OC.보종코드 = '생종' 
				GROUP BY NR.지점
				HAVING SUM(NR.월납P) >= 5000000
               )   CM
               ON  BR.점포코드 = CM.CD_BRANCH_M

    WHERE   --NR.CON_COMPANY = 'AAKG'		select * from 계약_장기신계약업로드
			--AND     
	LEFT(NR.계약일자, 6) = @계약년월

    AND     CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND OC.보종코드 = '일반' THEN '0' ELSE '1' END
        =   CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND OC.보종코드 = '일반' THEN '1' ELSE '1' END
                            
	AND		OC.납입주기 = '월납'
	--생보만
    AND			LEFT(NR.보험사코드, 4) = 'ISR1'
	--AND		(
	--		LEFT(NR.ISRCORPCD, 4) = 'ISR1' AND OC.PAIDMETHOD = '월납' AND OC.BOJONG_CODE = '생종' AND NR.MONNAPAMT >= 400000
	--	OR
	--		LEFT(NR.ISRCORPCD, 4) = 'ISR1' AND OC.PAIDMETHOD = '월납' AND OC.BOJONG_CODE = '생연' AND NR.MONNAPAMT >= 1000000
	--		)
	--2016.07.04
	AND		LEFT(NR.보험사코드, 4) = 'ISR1' AND OC.납입주기 = '월납' AND OC.보종코드 = '생종' --AND NR.월납P >= 300000
	
	--AND		(CASE WHEN @RECEIVE_STS = '' OR @RECEIVE_STS = '%' THEN '1' ELSE OC.RECEIVE_STS END)
	--	=	(CASE WHEN @RECEIVE_STS = '' OR @RECEIVE_STS = '%' THEN '1' ELSE @RECEIVE_STS END) 
	AND		(len(@본부코드)=0 OR NR.본부 = @본부코드)

	AND		(len(@지사코드)=0 OR NR.지사 = @지사코드)

	AND		(len(@지점코드)=0 OR NR.지점 = @지점코드)

	AND		(len(@사원코드)=0 OR NR.모집인사원코드 = @사원코드)

	AND		(len(@점포유형)=0 OR BR.점포유형 = @점포유형)
	 

	ORDER BY BR.순서3, NR.모집인사원명
	;

END

