


CREATE PROC [dbo].[P_RecruitTurnOutDivisionAnalysis03_점포별]
/*========================================================*/
-- 작성일   :   2016.07.22
-- 작성자   :   
-- 설명     :   리크루팅지사관리 - 조회(관심계약총괄(생보))
-- 변경이력 :	
-- EXEC USP_RecruitTurnOutDivisionAnalysis03_Sel01 'A600000','A601000',''		,'','201508'
-- EXEC P_RecruitTurnOutDivisionAnalysis03_점포별 '0000000113','',''		,'201607'
/*========================================================*/
 @점포코드				AS  NVARCHAR(10)
,@도입점포코드			AS  NVARCHAR(10)
-- @CD_REGION             AS  NVARCHAR(10)
--,@CD_DIVISION           AS  NVARCHAR(10)
--,@CD_BRANCH             AS  NVARCHAR(10)
,@점포유형				AS  NVARCHAR(10)
,@계약년월				AS  NVARCHAR(6)


AS

DECLARE	@CM_FIRSTDAY	AS	NVARCHAR(8)
,		@CM_LASTDAY		AS	NVARCHAR(8)
,		@P01_MON		AS	NVARCHAR(6)
,		@PM_FIRSTDAY	AS	NVARCHAR(8)
,		@PM_LASTDAY		AS	NVARCHAR(8)
,		@P02_MON		AS	NVARCHAR(6)
;

BEGIN
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;

		DECLARE @본부코드 NVARCHAR(10)	=	''
		DECLARE @지사코드 NVARCHAR(10)	=	''
		DECLARE @점포레벨 NVARCHAR(1)	=	''


		SELECT @점포레벨 = 점포레벨 FROM 점포마스터 WHERE 점포코드 = @점포코드		-- SELECT 점포명 FROM 점포마스터 WHERE 점포코드 = '0000000012'

		IF @점포레벨 = '2'
			BEGIN
				SET @본부코드 = @점포코드
				SET @지사코드 = ''
			END
		ELSE IF @점포레벨 = '4'
			BEGIN
				SELECT @본부코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @점포코드
				SET @지사코드 = @점포코드
			END
		ELSE IF @점포레벨 = '5'
			BEGIN
				SELECT @지사코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @점포코드
				SELECT @본부코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @지사코드
			END


    SET @CM_FIRSTDAY = @계약년월 + '01';
    SET @CM_LASTDAY = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, 1, CONVERT(DATETIME, @계약년월 + '01')), 112), 1, 6) + '01' AS DATETIME)), 112);

    SET @P01_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -1, CONVERT(DATETIME, @계약년월 + '01')), 112), 1, 6);
    SET @PM_FIRSTDAY = @P01_MON + '01';
    SET @PM_LASTDAY = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(@계약년월 + '01' AS DATETIME)), 112);

    SET @P02_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -2, CONVERT(DATETIME, @계약년월 + '01')), 112), 1, 6);


WITH CTE_NEWCONTRACT_A
(
    CD_DEPT
,   CD_TEAM
,   NO_EMP
,   YN_LEASEDISPLAY

,   PM_MEMBER
,   PM_COUNT
,   PM_MONNAPAMT

,   CM_MEMBER
,   CM_COUNT
,   CM_MONNAPAMT

,   F01
,   F02
,   F03
,   F05
,   F07
,   F09
,   F11
,   F13
,   F15
,   F17
)
AS
    (
    SELECT  --신계약 등록당시 소속으로 2015.01.08
            U1.CD_DEPT                              AS  CD_DEPT
    ,       U1.BR_TEAMCODE                          AS  CD_TEAM
    ,       U1.NO_EMP                               AS  NO_EMP
    ,       U1.YN_LEASEDISPLAY                      AS  YN_LEASEDISPLAY

    ,       ISNULL( U1.PM_MEMBER            , 0 )   AS  PM_MEMBER
    ,       ISNULL( U1.PM_COUNT             , 0 )   AS  PM_COUNT
    ,       ISNULL( U1.PM_MONNAPAMT         , 0 )   AS  PM_MONNAPAMT

    ,       ISNULL( U1.CM_MEMBER            , 0 )   AS  CM_MEMBER
    ,       ISNULL( U1.CM_COUNT             , 0 )   AS  CM_COUNT
    ,       ISNULL( U1.CM_MONNAPAMT         , 0 )   AS  CM_MONNAPAMT

    --장기보험
    ,       ISNULL( CM.F01                  , 0 )   AS  F01
    ,       ISNULL( CM.F02                  , 0 )   AS  F02
    ,       ISNULL( CM.F03                  , 0 )   AS  F03
    ,       ISNULL( CM.F05                  , 0 )   AS  F05
    ,       ISNULL( CM.F07                  , 0 )   AS  F07
    ,       ISNULL( CM.F09                  , 0 )   AS  F09
    ,       ISNULL( CM.F11                  , 0 )   AS  F11
    ,       ISNULL( CM.F13                  , 0 )   AS  F13
    ,       ISNULL( CM.F07                  , 0 )
        +   ISNULL( CM.F11                  , 0 )   AS  F15
    ,       ISNULL( CM.F09                  , 0 )
        +   ISNULL( CM.F13                  , 0 )   AS  F17
    FROM    (
            SELECT  U0.CD_DEPT                  AS  CD_DEPT
            ,       U0.NO_EMP                   AS  NO_EMP
            ,       MAX(U0.BR_TEAMCODE      )   AS  BR_TEAMCODE
            ,       MAX(U0.YN_LEASEDISPLAY  )   AS  YN_LEASEDISPLAY


            ,       SUM(U0.PM_MEMBER        )   AS  PM_MEMBER
            ,       SUM(U0.PM_COUNT         )   AS  PM_COUNT
            ,       SUM(U0.PM_MONNAPAMT     )   AS  PM_MONNAPAMT

            ,       SUM(U0.CM_MEMBER        )   AS  CM_MEMBER
            ,       SUM(U0.CM_COUNT         )   AS  CM_COUNT
            ,       SUM(U0.CM_MONNAPAMT     )   AS  CM_MONNAPAMT
            FROM    (
                    --전월 유실적
                    SELECT  NR.CD_BRANCH                AS  CD_DEPT
                    ,       NR.NO_EMP                   AS  NO_EMP
                    ,       MAX(NR.BR_TEAMCODE)         AS  BR_TEAMCODE

                    ,       1                           AS  PM_MEMBER
                    ,       COUNT(NR.CONTACTNO)         AS  PM_COUNT
                    ,       SUM(NR.MONNAPAMT)           AS  PM_MONNAPAMT

                    ,       0                           AS  CM_MEMBER
                    ,       0                           AS  CM_COUNT
                    ,       0                           AS  CM_MONNAPAMT

                    ,       MAX(CASE
                                WHEN LEFT(BR.과거조직코드, 3) = 'A90'
                                THEN 'F'
                                ELSE BR.점포영업유무
                                END)                    AS YN_LEASEDISPLAY      --영업중인 점포만 보이게 2012.11.14 박종규 차장님
                    FROM    (
                            --유실적 (장기 + 일반 + 자동차)		select * from 점포마스터 where 점포코드 = '0000000982' 0000000982 0000000310
                            SELECT  NR.모집인사원코드													AS NO_EMP
                            ,       DV.점포코드															AS CD_BRANCH
                            ,       BR.점포코드															AS BR_TEAMCODE
                            ,       CASE WHEN OC.납입주기 = '월납' THEN NR.증권번호 ELSE NULL END		AS CONTACTNO
                            ,       CASE WHEN OC.납입주기 = '월납' THEN OC.월납P ELSE 0 END				AS MONNAPAMT
                            --,     OC.MONNAPAMT        AS MONNAPAMT
                            FROM    계약_장기신계약업로드			NR		-- select * from 계약_장기신계약업로드 where 증권번호 = '41630458740000' select * from 사원마스터 where 사원코드 = '218683'
                                    LEFT OUTER JOIN 계약마스터		OC  ON  NR.보험사코드 = OC.보험사코드 AND NR.증권번호 = OC.증권번호
									LEFT OUTER JOIN 사원마스터		HU  ON  NR.모집인사원코드 = HU.사원코드
									LEFT OUTER JOIN 점포마스터		BR  ON  HU.점포코드 = BR.직상점포코드
									LEFT OUTER JOIN 점포마스터		DV  ON  BR.직상점포코드 = DV.점포코드

                            WHERE   1=1
                            --AND     NR.CON_COMPANY = 'AAKG'

                            AND     CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND OC.보종코드 = '일반' THEN '0' ELSE '1' END
                                =   CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND OC.보종코드 = '일반' THEN '1' ELSE '1' END
							AND		NR.모집인사원코드 IS NOT NULL
							 
                            AND     NR.계약일자 BETWEEN @PM_FIRSTDAY AND @PM_LASTDAY -- select * from 점포마스터 where 점포코드 = '0000000981' '0000000361' 0000001271 0000000232 0000000981
							
                            )										NR
                            LEFT OUTER JOIN 점포마스터				BR  ON  NR.CD_BRANCH = BR.점포코드
                            --LEFT OUTER JOIN IS_ACCCOMPANY       AC  ON  BR.점포코드 = AC.CD_DEPT  select * from 점포마스터 where LEFT(과거조직코드, 3) = 'A90'
                    WHERE   1=1

                    GROUP BY NR.CD_BRANCH, NR.NO_EMP

                    UNION ALL
                    --금월 유실적
                    SELECT  NR.CD_BRANCH                AS CD_DEPT
                    ,       NR.NO_EMP                   AS NO_EMP
                    ,       MAX(NR.BR_TEAMCODE)         AS BR_TEAMCODE

                    ,       0                           AS PM_MEMBER
                    ,       0                           AS PM_COUNT
                    ,       0                           AS PM_MONNAPAMT

                    ,       1                           AS CM_MEMBER
                    ,       COUNT(NR.CONTACTNO)         AS CM_COUNT
                    ,       SUM(NR.MONNAPAMT)           AS CM_MONNAPAMT

                    ,       MAX(CASE
                                WHEN LEFT(BR.과거조직코드, 3) = 'A90'
                                THEN 'F'
                                ELSE BR.점포영업유무
                                END)                    AS YN_LEASEDISPLAY      --영업중인 점포만 보이게 2012.11.14 박종규 차장님
                    FROM    (
                            --유실적 (장기 + 일반 + 자동차)
                            SELECT  NR.모집인사원코드         AS NO_EMP
                            ,       DV.점포코드					AS CD_BRANCH
                            ,       BR.점포코드					AS BR_TEAMCODE
                            ,       CASE WHEN OC.납입주기 = '월납' THEN NR.증권번호 ELSE NULL END		AS CONTACTNO
                            ,       CASE WHEN OC.납입주기 = '월납' THEN OC.월납P ELSE 0 END				AS MONNAPAMT
                            --,     OC.MONNAPAMT        AS MONNAPAMT
                            FROM    계약_장기신계약업로드   NR		-- select * from 계약_장기신계약업로드 where 모집인사원코드 = '214453'
                                    LEFT OUTER JOIN 계약마스터      OC  ON  NR.보험사코드 = OC.보험사코드 AND NR.증권번호 = OC.증권번호
									LEFT OUTER JOIN 사원마스터		HU  ON  NR.모집인사원코드 = HU.사원코드
									LEFT OUTER JOIN 점포마스터		BR  ON  HU.점포코드 = BR.직상점포코드
									LEFT OUTER JOIN 점포마스터		DV  ON  BR.직상점포코드 = DV.점포코드
                            WHERE   1=1
                            --AND     NR.CON_COMPANY = 'AAKG'

                            AND     CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND OC.보종코드 = '일반' THEN '0' ELSE '1' END
                                =   CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND OC.보종코드 = '일반' THEN '1' ELSE '1' END
							
							AND		NR.모집인사원코드 IS NOT NULL
                            AND     NR.계약일자 BETWEEN @CM_FIRSTDAY AND @CM_LASTDAY		--'20150801' AND '20150831'
                            )                                   NR
                            LEFT OUTER JOIN 점포마스터             BR  ON  NR.CD_BRANCH = BR.점포코드
                            --LEFT OUTER JOIN IS_ACCCOMPANY       AC  ON  BR.점포코드 = AC.CD_DEPT
                    WHERE   1=1

                    GROUP BY NR.CD_BRANCH, NR.NO_EMP
                    )   U0
            GROUP BY U0.CD_DEPT, U0.NO_EMP
            )	U1
            LEFT OUTER JOIN (
                            --장기보험
                            SELECT      CD_BRANCH_M =   BR.점포코드
                            ,           NO_EMP      =   NR.모집인사원코드

                            --생보 건수, 월납P
                            ,           F01         =   ISNULL(SUM(CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR1' AND OC.납입주기 = '월납' THEN 1 ELSE 0 END), 0)
                            ,           F02         =   ISNULL(SUM(CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR1' AND OC.납입주기 = '월납' THEN NR.월납P ELSE 0 END), 0)
                            --생보종신 건수, 월납P
                            ,           F03         =   ISNULL(SUM(CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR1' AND OC.납입주기 = '월납' AND OC.보종코드 = '생종' THEN 1 ELSE 0 END), 0)
                            ,           F05         =   ISNULL(SUM(CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR1' AND OC.납입주기 = '월납' AND OC.보종코드 = '생종' THEN NR.월납P ELSE 0 END), 0)
                            --생보종신 월납P40만 이상 100만 미만 건수
                            ,           F07         =   ISNULL(SUM(CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR1' AND OC.납입주기 = '월납' AND OC.보종코드 = '생종' AND NR.월납P >= 400000 THEN 1 ELSE 0 END), 0)
                            --생보종신 월납P40만 이상 100만 미만 월납P
                            ,           F09         =   ISNULL(SUM(CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR1' AND OC.납입주기 = '월납' AND OC.보종코드 = '생종' AND NR.월납P >= 400000 THEN NR.월납P ELSE 0 END), 0)
                            --생보연금 월납P100만 이상 건수
                            ,           F11         =   ISNULL(SUM(CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR1' AND OC.납입주기 = '월납' AND OC.보종코드 = '생연' AND NR.월납P >= 1000000 THEN 1 ELSE 0 END), 0)
                            --생보연금 월납P100만 이상 월납P
                            ,           F13         =   ISNULL(SUM(CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR1' AND OC.납입주기 = '월납' AND OC.보종코드 = '생연' AND NR.월납P >= 1000000 THEN NR.월납P ELSE 0 END), 0)
                            ----생보종신 월납P40만 이상 건수
                            --,           F15         =   ISNULL(SUM(CASE WHEN LEFT(NR.ISRCORPCD, 4) = 'ISR1' AND OC.PAIDMETHOD = '월납' AND OC.BOJONG_CODE = '생종' AND NR.MONNAPAMT >= 400000 THEN 1 ELSE 0 END), 0)
                            ----생보종신 월납P40만 이상 월납P
                            --,           F17         =   ISNULL(SUM(CASE WHEN LEFT(NR.ISRCORPCD, 4) = 'ISR1' AND OC.PAIDMETHOD = '월납' AND OC.BOJONG_CODE = '생종' AND NR.MONNAPAMT >= 400000 THEN NR.MONNAPAMT ELSE 0 END), 0)
							

                            FROM        계약_장기신계약업로드               NR  --WITH(NOLOCK INDEX=IX_IS_NEWRECEIPTION_DATA1)		select * from 점포마스터 where 점포코드 = '0000000238' 0000000975where 과거조직코드 = 'A108001'
                                        LEFT OUTER JOIN 계약마스터			OC  ON  NR.보험사코드 = OC.보험사코드 AND NR.증권번호 = OC.증권번호
										LEFT OUTER JOIN 사원마스터		HU  ON  NR.모집인사원코드 = HU.사원코드
										LEFT OUTER JOIN 점포마스터		BR  ON  HU.점포코드 = BR.점포코드

                            WHERE       1=1

                            --AND         NR.CON_COMPANY = 'AAKG'
                            AND         NR.계약일자 BETWEEN @CM_FIRSTDAY AND @CM_LASTDAY
                            --생보만
                            AND         LEFT(NR.보험사코드, 4) = 'ISR1'

                            GROUP BY    BR.점포코드
                            ,           NR.모집인사원코드
                            )   CM
                ON  U1.CD_DEPT = CM.CD_BRANCH_M AND U1.NO_EMP = CM.NO_EMP
            
    WHERE   U1.NO_EMP IS NOT NULL
    )

, CTE_NEWCONTRACT_B
(
    CD_BRANCH
--전월수수료, 금월수수료
,   PM_PAYTOTAL
,   CM_PAYTOTAL
--생보 건수, 월납P
,   BASE_AMT
,   IPBO_AMT
)
AS
    (
    SELECT  CD_BRANCH
    ,       SUM(PB.PM_PAYTOTAL)     AS PM_PAYTOTAL
    ,       SUM(PB.CM_PAYTOTAL)     AS CM_PAYTOTAL
    ,       SUM(PB.BASE_AMT)        AS BASE_AMT
    ,       SUM(PB.IPBO_AMT)        AS IPBO_AMT
    FROM    (
            --전월수수료		select top 1 * from IS_INCOMETOTAL
            SELECT  AC.점포코드          AS CD_BRANCH
            ,       SUM(CT.PAYTOTAL)    AS PM_PAYTOTAL
            ,       0                   AS CM_PAYTOTAL
            ,       0                   AS BASE_AMT
            ,       0                   AS IPBO_AMT
            FROM    IS_INCOMETOTAL                  CT  WITH (NOLOCK)
                    LEFT OUTER JOIN 점포마스터   AC   (NOLOCK) ON  CT.CD_COMPANY = AC.점포코드
                    LEFT OUTER JOIN (
                                    SELECT  CD_COMPANY
                                    FROM    IS_INCOMETOTAL (NOLOCK) 
                                    WHERE   ACCYYMM = @P02_MON
                                    AND     CD_COMPANY NOT IN ('0000000001','0000000010','0000000271')		-- select * from 점포마스터 where 과거점포코드 IN ('AAAA','AAKG','AAKH')
                                    GROUP BY CD_COMPANY
                                    HAVING SUM(PAYTOTAL) <> 0
                                    )               SB  ON  CT.CD_COMPANY = SB.CD_COMPANY
            WHERE   1=1
            AND     CT.ACCYYMM = @P02_MON
            AND     LEFT(CT.ISRCORPCD, 3) = 'ISR'
            AND     CT.CD_COMPANY NOT IN ('0000000001','0000000010','0000000271')
            AND     SB.CD_COMPANY IS NOT NULL

            GROUP BY AC.점포코드

            UNION ALL
            --금월수수료
            SELECT  AC.점포코드          AS CD_BRANCH
            ,       0                   AS PM_PAYTOTAL
            ,       SUM(CT.PAYTOTAL)    AS CM_PAYTOTAL
            ,       0                   AS BASE_AMT
            ,       0                   AS IPBO_AMT
            FROM    IS_INCOMETOTAL                  CT  WITH (NOLOCK)
                    LEFT OUTER JOIN 점포마스터   AC   (NOLOCK) ON  CT.CD_COMPANY = AC.점포코드
                    LEFT OUTER JOIN (
                                    SELECT  CD_COMPANY
                                    FROM    IS_INCOMETOTAL (NOLOCK) 
                                    WHERE   ACCYYMM = @P01_MON
                                    AND     CD_COMPANY NOT IN ('0000000001','0000000010','0000000271')
                                    GROUP BY CD_COMPANY
                                    HAVING SUM(PAYTOTAL) <> 0
                                    )               SB  ON  CT.CD_COMPANY = SB.CD_COMPANY
            WHERE   1=1
            AND     CT.ACCYYMM = @P01_MON
            AND     LEFT(CT.ISRCORPCD, 3) = 'ISR'
            AND     CT.CD_COMPANY NOT IN ('0000000001','0000000010','0000000271')
            AND     SB.CD_COMPANY IS NOT NULL

            GROUP BY AC.점포코드

            UNION ALL
            --입보
            SELECT  GS.점포코드		AS CD_BRANCH
            ,       0               AS PM_PAYTOTAL
            ,       0               AS CM_PAYTOTAL
            ,       GS.기준액		AS BASE_AMT
            ,       GS.입보총액     AS IPBO_AMT
            FROM    BR_GUARANTEE_SHORTS_BRANCH      GS			-- select * from BR_GUARANTEE_SHORTS_BRANCH		select * from 점포마스터 where 점포코드 = '0000000230'
            WHERE   GS.업적년월 = @P01_MON   --한달전		
            )   PB
    GROUP BY PB.CD_BRANCH
    )

, CTE_NEWCONTRACT_C
(
    NM_REGION
,   CD_REGION
,   NM_DIVISION
,   CD_DIVISION
,   NM_BRANCH
,   CD_BRANCH
,   NM_RISKTYPE

,   NO_SORT1
,   NO_SORT2
,   ROW_LEVEL

,   PM_MEMBER
,   PM_COUNT
,   PM_MONNAPAMT

,   CM_MEMBER
,   CM_COUNT
,   CM_MONNAPAMT

,   F01
,   F02
,   F03
,   F04
,   F05
,   F06
,   F07
,   F08
,   F09
,   F10
,   F11
,   F12
,   F13
,   F14
,   F15
,   F16
,   F17
,   F18

--전월수수료, 금월수수료
,   PM_PAYTOTAL
,   CM_PAYTOTAL
,   PAY_BALANCE

--생보 건수, 월납P
,   BASE_AMT
,   IPBO_AMT
,   IPBO_BALANCE
)
AS
    (
    /*------------------------------------------------------------------------------------------------*/
	--본부별 / 지사별 / 지점별 조회
	-- 3 : 전체계
	-- 2 : 본부별
	-- 1 : 지사별
	-- 0 : 지점별
    /*------------------------------------------------------------------------------------------------*/
    SELECT  NM_REGION       =   CASE (GROUPING(RG.점포코드) + GROUPING(DV.점포코드) + GROUPING(BR.점포코드))
                                WHEN 0 THEN MAX(RG.점포명_단축)
                                WHEN 1 THEN MAX(RG.점포명_단축)
                                WHEN 2 THEN CASE WHEN MAX(RG.점포명_단축) = '본사' THEN '본사' ELSE MAX(RG.점포명_단축) END
                                WHEN 3 THEN '회사계'
                                END
    ,       CD_REGION       =   RG.점포코드
    ,       NM_DIVISION     =   CASE (GROUPING(RG.점포코드) + GROUPING(DV.점포코드) + GROUPING(BR.점포코드))
                                WHEN 0 THEN MAX(DV.점포명)
                                WHEN 1 THEN MAX(DV.점포명)
                                WHEN 2 THEN CAST(COUNT(DISTINCT DV.점포코드) AS VARCHAR(5))
                                WHEN 3 THEN CAST(COUNT(DISTINCT DV.점포코드) AS VARCHAR(5))
                                END
    ,       CD_DIVISION     =   DV.점포코드
    ,       NM_BRANCH       =   CASE (GROUPING(RG.점포코드) + GROUPING(DV.점포코드) + GROUPING(BR.점포코드))
                                WHEN 0 THEN MAX(BR.점포명)
                                WHEN 1 THEN CAST(COUNT(DISTINCT BR.점포코드) AS VARCHAR(5))
                                WHEN 2 THEN CAST(COUNT(DISTINCT BR.점포코드) AS VARCHAR(5))
                                WHEN 3 THEN CAST(COUNT(DISTINCT BR.점포코드) AS VARCHAR(5))
                                END
    ,       CD_BRANCH       =   BR.점포코드
    ,       NM_RISKTYPE     =   CASE (GROUPING(RG.점포코드) + GROUPING(DV.점포코드) + GROUPING(BR.점포코드))
                                WHEN 0 THEN MIN(S2.NM_CODE)
                                WHEN 1 THEN ''
                                WHEN 2 THEN ''
                                WHEN 3 THEN ''
                                END

    ,       NO_SORT1        =   CASE WHEN RG.점포코드 = '0000000010' THEN 999999 ELSE MIN(BR.순서1) END		-- select * from 점포마스터 where 과거조직코드 = 'A000101'
    ,       NO_SORT2        =   MIN(DV.순서1)
    ,       ROW_LEVEL       =   CASE (GROUPING(RG.점포코드) + GROUPING(DV.점포코드) + GROUPING(BR.점포코드))
                                WHEN 0 THEN '4'
                                WHEN 1 THEN '3'
                                WHEN 2 THEN '2'
                                WHEN 3 THEN '1'
                                END

    --생손보 전월,금월
    ,       PM_MEMBER       =   ISNULL(SUM(CT.PM_MEMBER), 0)
    ,       PM_COUNT        =   ISNULL(SUM(CT.PM_COUNT), 0)
    ,       PM_MONNAPAMT    =   ISNULL(SUM(CT.PM_MONNAPAMT), 0)

    ,       CM_MEMBER       =   ISNULL(SUM(CT.CM_MEMBER), 0)
    ,       CM_COUNT        =   ISNULL(SUM(CT.CM_COUNT), 0)
    ,       CM_MONNAPAMT    =   ISNULL(SUM(CT.CM_MONNAPAMT), 0)
    --생건수, 월납P
    ,       F01             =   ISNULL(SUM(CT.F01), 0)
    ,       F02             =   ISNULL(SUM(CT.F02), 0)
    --종신 건수, 점유율
    ,       F03             =   ISNULL(SUM(CT.F03), 0)
    ,       F04             =   CASE WHEN ISNULL(SUM(CT.F01), 0) = 0 THEN 0 ELSE ISNULL(SUM(CT.F03), 0) * 1.0 / ISNULL(SUM(CT.F01), 0) * 100 END
    --종신 월납P, 점유율
    ,       F05             =   ISNULL(SUM(CT.F05), 0)
    ,       F06             =   CASE WHEN ISNULL(SUM(CT.F02), 0) = 0 THEN 0 ELSE ISNULL(SUM(CT.F05), 0) * 1.0 / ISNULL(SUM(CT.F02), 0) * 100 END
    --종신월납P 40만 이상 건수, 점유율
    ,       F07             =   ISNULL(SUM(CT.F07), 0)
    ,       F08             =   CASE WHEN ISNULL(SUM(CT.F01), 0) = 0 THEN 0 ELSE ISNULL(SUM(CT.F07), 0) * 1.0 / ISNULL(SUM(CT.F01), 0) * 100 END
    --종신월납P 40만 이상 월납P, 점유율
    ,       F09             =   ISNULL(SUM(CT.F09), 0)
    ,       F10             =   CASE WHEN ISNULL(SUM(CT.F02), 0) = 0 THEN 0 ELSE ISNULL(SUM(CT.F09), 0) * 1.0 / ISNULL(SUM(CT.F02), 0) * 100 END
    --종신월납P 100만 이상 건수, 점유율
    ,       F11             =   ISNULL(SUM(CT.F11), 0)
    ,       F12             =   CASE WHEN ISNULL(SUM(CT.F01), 0) = 0 THEN 0 ELSE ISNULL(SUM(CT.F11), 0) * 1.0 / ISNULL(SUM(CT.F01), 0) * 100 END
    --종신월납P 100만 이상 월납P, 점유율
    ,       F13             =   ISNULL(SUM(CT.F13), 0)
    ,       F14             =   CASE WHEN ISNULL(SUM(CT.F02), 0) = 0 THEN 0 ELSE ISNULL(SUM(CT.F13), 0) * 1.0 / ISNULL(SUM(CT.F02), 0) * 100 END
    --종신월납P 40만 + 100만 이상 건수, 점유율
    ,       F15             =   ISNULL(SUM(CT.F15), 0)
    ,       F16             =   CASE WHEN ISNULL(SUM(CT.F01), 0) = 0 THEN 0 ELSE ISNULL(SUM(CT.F15), 0) * 1.0 / ISNULL(SUM(CT.F01), 0) * 100 END
    --종신월납P 40만 + 100만 이상 월납P, 점유율
    ,       F17             =   ISNULL(SUM(CT.F17), 0)
    ,       F18             =   CASE WHEN ISNULL(SUM(CT.F02), 0) = 0 THEN 0 ELSE ISNULL(SUM(CT.F17), 0) * 1.0 / ISNULL(SUM(CT.F02), 0) * 100 END



    --수수료
    ,       PM_PAYTOTAL     =   CASE (GROUPING(RG.점포코드) + GROUPING(DV.점포코드) + GROUPING(BR.점포코드))
                                WHEN 0 THEN ISNULL(MIN(PB.PM_PAYTOTAL), 0)
                                WHEN 1 THEN ISNULL(MIN(PD.PM_PAYTOTAL), 0)
                                WHEN 2 THEN ISNULL(MIN(PG.PM_PAYTOTAL), 0)
                                WHEN 3 THEN (SELECT SUM(PM_PAYTOTAL) FROM CTE_NEWCONTRACT_B)
                                END
    ,       CM_PAYTOTAL     =   CASE (GROUPING(RG.점포코드) + GROUPING(DV.점포코드) + GROUPING(BR.점포코드))
                                WHEN 0 THEN ISNULL(MIN(PB.CM_PAYTOTAL), 0)
                                WHEN 1 THEN ISNULL(MIN(PD.CM_PAYTOTAL), 0)
                                WHEN 2 THEN ISNULL(MIN(PG.CM_PAYTOTAL), 0)
                                WHEN 3 THEN (SELECT SUM(CM_PAYTOTAL) FROM CTE_NEWCONTRACT_B)
                                END
    ,       PAY_BALANCE     =   CASE (GROUPING(RG.점포코드) + GROUPING(DV.점포코드) + GROUPING(BR.점포코드))
                                WHEN 0 THEN ISNULL(MIN(PB.CM_PAYTOTAL), 0) - ISNULL(MIN(PB.PM_PAYTOTAL), 0)
                                WHEN 1 THEN ISNULL(MIN(PD.CM_PAYTOTAL), 0) - ISNULL(MIN(PD.PM_PAYTOTAL), 0)
                                WHEN 2 THEN ISNULL(MIN(PG.CM_PAYTOTAL), 0) - ISNULL(MIN(PG.PM_PAYTOTAL), 0)
                                WHEN 3 THEN (SELECT SUM(CM_PAYTOTAL) - SUM(PM_PAYTOTAL) FROM CTE_NEWCONTRACT_B)
                                END
    --입보
    ,       BASE_AMT        =   CASE (GROUPING(RG.점포코드) + GROUPING(DV.점포코드) + GROUPING(BR.점포코드))
                                WHEN 0 THEN ISNULL(MIN(PB.BASE_AMT), 0)
                                WHEN 1 THEN ISNULL(MIN(PD.BASE_AMT), 0)
                                WHEN 2 THEN ISNULL(MIN(PG.BASE_AMT), 0)
                                WHEN 3 THEN (SELECT SUM(BASE_AMT) FROM CTE_NEWCONTRACT_B)
                                END
    ,       IPBO_AMT        =   CASE (GROUPING(RG.점포코드) + GROUPING(DV.점포코드) + GROUPING(BR.점포코드))
                                WHEN 0 THEN ISNULL(MIN(PB.IPBO_AMT), 0)
                                WHEN 1 THEN ISNULL(MIN(PD.IPBO_AMT), 0)
                                WHEN 2 THEN ISNULL(MIN(PG.IPBO_AMT), 0)
                                WHEN 3 THEN (SELECT SUM(IPBO_AMT) FROM CTE_NEWCONTRACT_B)
                                END
    ,       IPBO_BALANCE    =   CASE (GROUPING(RG.점포코드) + GROUPING(DV.점포코드) + GROUPING(BR.점포코드))
                                WHEN 0 THEN ISNULL(MIN(PB.IPBO_AMT), 0) - ISNULL(MIN(PB.BASE_AMT), 0)
                                WHEN 1 THEN ISNULL(MIN(PD.IPBO_AMT), 0) - ISNULL(MIN(PD.BASE_AMT), 0)
                                WHEN 2 THEN ISNULL(MIN(PG.IPBO_AMT), 0) - ISNULL(MIN(PG.BASE_AMT), 0)
                                WHEN 3 THEN (SELECT SUM(IPBO_AMT) - SUM(BASE_AMT) FROM CTE_NEWCONTRACT_B)
                                END

    FROM    (
            SELECT  CT.*
            FROM    CTE_NEWCONTRACT_A   CT

            UNION ALL
            SELECT  BR.점포코드 AS  CD_DEPT
            ,       ''          AS  CD_TEAM
            ,       ''          AS  NO_EMP
            ,       ''          AS  YN_LEASEDISPLAY

            ,       0           AS  PM_MEMBER
            ,       0           AS  PM_COUNT
            ,       0           AS  PM_MONNAPAMT

            ,       0           AS  CM_MEMBER
            ,       0           AS  CM_COUNT
            ,       0           AS  CM_MONNAPAMT

            ,       0           AS  F01
            ,       0           AS  F02
            ,       0           AS  F03
            ,       0           AS  F05
            ,       0           AS  F07
            ,       0           AS  F09
            ,       0           AS  F11
            ,       0           AS  F13
            ,       0           AS  F15
            ,       0           AS  F17

            FROM    점포마스터                          BR
                    LEFT OUTER JOIN CTE_NEWCONTRACT_A   NC  ON  BR.점포코드 = NC.CD_DEPT
            WHERE   BR.점포레벨 = '5'
            AND     BR.사용여부 = 'T'
            AND     BR.지역코드 <> 'AA'
            AND     NC.CD_DEPT IS NULL
            )                                       CT
            LEFT OUTER JOIN 사원마스터              HU  ON  CT.NO_EMP = HU.사원코드
            LEFT OUTER JOIN 점포마스터			    TG  ON  CT.CD_TEAM = TG.팀
            LEFT OUTER JOIN SY_HRCODE               S1  ON  S1.CL_CODE = 'IS10' AND HU.직책코드 = S1.CD_CODE

            LEFT OUTER JOIN 점포마스터                 BR  ON  CT.CD_DEPT = BR.점포코드
            LEFT OUTER JOIN 점포마스터                 DV  ON  BR.직상점포코드 = DV.점포코드
            LEFT OUTER JOIN 점포마스터                 RG  ON  DV.직상점포코드 = RG.점포코드
            --피도입지사
			--INNER JOIN DBO.[UFN_GET_TURN_OUT_BRANCH](@CD_REGION, @CD_DIVISION)	SS	ON	BR.CD_DEPT = SS.CD_DEPT
			--피도입지사 이하 지점 포함
			INNER JOIN DBO.[UFN_GET_TURN_OUT_DIVISION](@본부코드, @지사코드)	SS	ON	DV.점포코드 = SS.점포코드
            LEFT OUTER JOIN CTE_NEWCONTRACT_B       PB  ON  CT.CD_DEPT = PB.CD_BRANCH
            LEFT OUTER JOIN (
                            SELECT  DV.점포코드              AS CD_DIVISION
                            ,       SUM(CT.PM_PAYTOTAL)     AS PM_PAYTOTAL
                            ,       SUM(CT.CM_PAYTOTAL)     AS CM_PAYTOTAL
                            ,       SUM(CT.BASE_AMT)        AS BASE_AMT
                            ,       SUM(CT.IPBO_AMT)        AS IPBO_AMT
                            FROM    CTE_NEWCONTRACT_B           CT
                                    LEFT OUTER JOIN 점포마스터     BR  ON  CT.CD_BRANCH = BR.점포코드
                                    LEFT OUTER JOIN 점포마스터     DV  ON  BR.직상점포코드 = DV.점포코드
                            GROUP BY DV.점포코드
                            )                       PD  ON  DV.점포코드 = PD.CD_DIVISION
            LEFT OUTER JOIN (
                            SELECT  RG.점포코드              AS CD_REGION
                            ,       SUM(CT.PM_PAYTOTAL)     AS PM_PAYTOTAL
                            ,       SUM(CT.CM_PAYTOTAL)     AS CM_PAYTOTAL
                            ,       SUM(CT.BASE_AMT)        AS BASE_AMT
                            ,       SUM(CT.IPBO_AMT)        AS IPBO_AMT
                            FROM    CTE_NEWCONTRACT_B           CT
                                    LEFT OUTER JOIN 점포마스터     BR  ON  CT.CD_BRANCH = BR.점포코드
                                    LEFT OUTER JOIN 점포마스터     DV  ON  BR.직상점포코드 = DV.점포코드
                                    LEFT OUTER JOIN 점포마스터     RG  ON  DV.직상점포코드 = RG.점포코드
                            GROUP BY RG.점포코드
                            )                       PG  ON  RG.점포코드 = PG.CD_REGION

            LEFT OUTER JOIN 점포마스터				AC  ON  BR.점포코드 = AC.점포코드
            LEFT OUTER JOIN SY_HRCODE               S2  ON  S2.CL_CODE = 'IS159' AND AC.점포유형 = S2.CD_CODE

    WHERE   1=1
    AND     RG.점포코드 IS NOT NULL
    --AND       DV.점포코드 IS NOT NULL
    AND     ISNULL(BR.점포코드, '') <> ''

	AND		(len(@점포유형)=0 OR AC.점포유형 = @점포유형)

	AND		(len(@도입점포코드)=0 OR DV.점포코드 = @도입점포코드)

    GROUP BY RG.점포코드, DV.점포코드, BR.점포코드--, TG.팀, HU.사원코드
    WITH  ROLLUP
    --HAVING (GROUPING(RG.점포코드) + GROUPING(DV.점포코드) + GROUPING(BR.점포코드)) > 0
    )

    SELECT  AA.*
    FROM	CTE_NEWCONTRACT_C	AA
	WHERE	AA.ROW_LEVEL <> '1'

    ORDER BY AA.NO_SORT1, AA.NO_SORT2, AA.ROW_LEVEL
    ;
END


