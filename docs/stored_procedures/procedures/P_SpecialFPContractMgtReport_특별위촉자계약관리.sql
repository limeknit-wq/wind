-- =============================================
-- Author:		S.H.J	
-- Create date: 2016.10.13
-- Description:	특별위촉자 계약관리

-- EXEC P_SpecialFPContractMgtReport_특별위촉자계약관리 '0000000001','20160701','20160731','%','201607'
-- =============================================
CREATE PROCEDURE [dbo].[P_SpecialFPContractMgtReport_특별위촉자계약관리]
@점포코드		AS NVARCHAR(10)
, @시작일자		AS NVARCHAR(8)
, @종료일자		AS NVARCHAR(8) 
, @실적기준		AS NVARCHAR(10)
, @유지율		AS NVARCHAR(6) 

AS
DECLARE @CD_TEAM        AS NVARCHAR(100)
,       @NO_EMP         AS NVARCHAR(100)
,       @PREMIUM_GB     AS NVARCHAR(1)
,       @BASE_GB        AS NVARCHAR(1)
,       @BASE_GAP       AS INT
,       @MONTH_GAP      AS INT
BEGIN

	SET NOCOUNT ON;

	--SET @CD_TEAM        = CONVERT( NVARCHAR, '%'        );  -- 팀 (신촌:1040010001)
	SET @PREMIUM_GB     = CONVERT( NVARCHAR, 'A'        );  -- 월납P
	SET @BASE_GB        = CONVERT( NVARCHAR, 'B'        );  -- 연체기준
	SET @BASE_GAP       = DATEDIFF( MM
	                              , CONVERT( NVARCHAR
	                                       , DATEADD( DD
	                                                , -( DAY( CAST( @시작일자 AS DATETIME ) ) - 1 )
	                                                , CAST( @시작일자 AS DATETIME )
	                                                )
	                                       , 112
	                                       )
	                              , CONVERT( NVARCHAR
	                                       , DATEADD( MM
	                                                , 1
	                                                , (
	                                                    CAST( @종료일자 AS DATETIME )
	                                                  - DAY( CAST( @종료일자 AS DATETIME ) )
	                                                  )
	                                                )
	                                       , 112
	                                       )
	                              );
	SET @MONTH_GAP      = CONVERT( INT, @BASE_GAP        ) + 1;

	/************************************************************************************************************************************************************************************
	  0.집계성 테이블
	*************************************************************************************************************************************************************************************/
	CREATE TABLE #TEMP_최종결과(
		본부					VARCHAR(10)
	,	본부명					VARCHAR(100)
	,	지사					VARCHAR(10)
	,	지사명					VARCHAR(100)
	,	지점					VARCHAR(10)
	,	지점명					VARCHAR(100)
	,	팀						VARCHAR(10)
	,	팀명					VARCHAR(100)
	,	레벨					INT 
	,   순서					BIGINT 


	,	사원코드				VARCHAR(10)
	,	사원명					VARCHAR(30)

	,	업적내역_합산_건		INT
	,	업적내역_합산_월납P		NUMERIC(18,0)

	--,	업적내역_월평균_건		INT
	--,	업적내역_월평균_월납P	NUMERIC(18,0)

	,	모집고02_02 			NUMERIC(18,0)
	,	유지고02_02 			NUMERIC(18,0)
	,	비율02_02				NUMERIC(18,2)

	,	모집고03_03 			NUMERIC(18,0)
	,	유지고03_03 			NUMERIC(18,0)
	,	비율03_03 				NUMERIC(18,2)

	,	모집고04_04 			NUMERIC(18,0)
	,	유지고04_04 			NUMERIC(18,0)
	,	비율04_04 				NUMERIC(18,2)
		
	,	모집고05_05 			NUMERIC(18,0)
	,	유지고05_05				NUMERIC(18,0)
	,	비율05_05 				NUMERIC(18,2)

	,	모집고06_06 			NUMERIC(18,0)
	,	유지고06_06 			NUMERIC(18,0)
	,	비율06_06				NUMERIC(18,2)

	,	모집고02_06 			NUMERIC(18,0)
	,	유지고02_06 			NUMERIC(18,0)
	,	비율02_06				NUMERIC(18,2)

	,	모집고07_07 			NUMERIC(18,0)
	,	유지고07_07 			NUMERIC(18,0)
	,	비율07_07				NUMERIC(18,2)

	,	모집고08_08 			NUMERIC(18,0)
	,	유지고08_08 			NUMERIC(18,0)
	,	비율08_08				NUMERIC(18,2)

	,	모집고09_09 			NUMERIC(18,0)
	,	유지고09_09 			NUMERIC(18,0)
	,	비율09_09				NUMERIC(18,2)

	,	모집고10_10 			NUMERIC(18,0)
	,	유지고10_10 			NUMERIC(18,0)
	,	비율10_10				NUMERIC(18,2)

	,	모집고11_11 			NUMERIC(18,0)
	,	유지고11_11 			NUMERIC(18,0)
	,	비율11_11				NUMERIC(18,2)

	,	모집고12_12 			NUMERIC(18,0)
	,	유지고12_12 			NUMERIC(18,0)
	,	비율12_12				NUMERIC(18,2)

	,	모집고13_13 			NUMERIC(18,0)
	,	유지고13_13 			NUMERIC(18,0)
	,	비율13_13				NUMERIC(18,2)

	,	모집고07_13 			NUMERIC(18,0)
	,	유지고07_13 			NUMERIC(18,0)
	,	비율07_13				NUMERIC(18,2)

	,	모집고02_13 			NUMERIC(18,0)
	,	유지고02_13 			NUMERIC(18,0)
	,	비율02_13				NUMERIC(18,2)

	,	모집고14_14 			NUMERIC(18,0)
	,	유지고14_14 			NUMERIC(18,0)
	,	비율14_14				NUMERIC(18,2)

	,	모집고15_15 			NUMERIC(18,0)
	,	유지고15_15 			NUMERIC(18,0)
	,	비율15_15				NUMERIC(18,2)

	,	모집고16_16 			NUMERIC(18,0)
	,	유지고16_16 			NUMERIC(18,0)
	,	비율16_16				NUMERIC(18,2)

	,	모집고17_17 			NUMERIC(18,0)
	,	유지고17_17 			NUMERIC(18,0)
	,	비율17_17				NUMERIC(18,2)

	,	모집고18_18 			NUMERIC(18,0)
	,	유지고18_18 			NUMERIC(18,0)
	,	비율18_18				NUMERIC(18,2)

	,	모집고14_18 			NUMERIC(18,0)
	,	유지고14_18 			NUMERIC(18,0)
	,	비율14_18		 		NUMERIC(18,2)

	,	모집고02_18 			NUMERIC(18,0)
	,	유지고02_18 			NUMERIC(18,0)
	,	비율02_18				NUMERIC(18,2)

	)

	/************************************************************************************************************************************************************************************
	  1-1. 기본자료 집계....
	*************************************************************************************************************************************************************************************/
	SELECT  CT.CD_REGION                AS 본부
	,		MAX(CT.NM_REGION)			AS 본부명
    ,       CT.CD_DIVISION              AS 지사
	,       MAX(CT.NM_DIVISION)         AS 지사명
    ,       CT.CD_BRANCH                AS 지점
	,       MAX(CT.NM_BRANCH)           AS 지점명
    ,       CT.CD_TEAM                  AS 팀
	,       MAX(CT.NM_TEAM)             AS 팀명
    ,       CT.NO_EMP                   AS 사원코드
	,       MAX(CT.NM_KORNAME)          AS 사원명

    --2회차
    ,       SUM(CT.모집고02_02_AMT)       AS 모집고02_02
    ,       SUM(CT.유지고02_02_AMT)       AS 유지고02_02

    --3회차
    ,       SUM(CT.모집고03_03_AMT)       AS 모집고03_03
    ,       SUM(CT.유지고03_03_AMT)       AS 유지고03_03

    --4회차
    ,       SUM(CT.모집고04_04_AMT)       AS 모집고04_04
    ,       SUM(CT.유지고04_04_AMT)       AS 유지고04_04

    --5회차
    ,       SUM(CT.모집고05_05_AMT)       AS 모집고05_05
    ,       SUM(CT.유지고05_05_AMT)       AS 유지고05_05

    --6회차
    ,       SUM(CT.모집고06_06_AMT)       AS 모집고06_06
    ,       SUM(CT.유지고06_06_AMT)       AS 유지고06_06

    --2~6회차
    ,       SUM(CT.모집고02_06_AMT)       AS 모집고02_06
    ,       SUM(CT.유지고02_06_AMT)       AS 유지고02_06

    --7회차
    ,       SUM(CT.모집고07_07_AMT)       AS 모집고07_07
    ,       SUM(CT.유지고07_07_AMT)       AS 유지고07_07

    --8회차
    ,       SUM(CT.모집고08_08_AMT)       AS 모집고08_08
    ,       SUM(CT.유지고08_08_AMT)       AS 유지고08_08

    --9회차
    ,       SUM(CT.모집고09_09_AMT)       AS 모집고09_09
    ,       SUM(CT.유지고09_09_AMT)       AS 유지고09_09

    --10회차
    ,       SUM(CT.모집고10_10_AMT)       AS 모집고10_10
    ,       SUM(CT.유지고10_10_AMT)       AS 유지고10_10

    --11회차
    ,       SUM(CT.모집고11_11_AMT)       AS 모집고11_11
    ,       SUM(CT.유지고11_11_AMT)       AS 유지고11_11

    --12회차
    ,       SUM(CT.모집고12_12_AMT)       AS 모집고12_12
    ,       SUM(CT.유지고12_12_AMT)       AS 유지고12_12

    --13회차
    ,       SUM(CT.모집고13_13_AMT)       AS 모집고13_13
    ,       SUM(CT.유지고13_13_AMT)       AS 유지고13_13

    --7~13회차
    ,       SUM(CT.모집고07_13_AMT)       AS 모집고07_13
    ,       SUM(CT.유지고07_13_AMT)       AS 유지고07_13

    --2~13회차
    ,       SUM(CT.모집고02_13_AMT)       AS 모집고02_13
    ,       SUM(CT.유지고02_13_AMT)       AS 유지고02_13

    --14회차
    ,       SUM(CT.모집고14_14_AMT)       AS 모집고14_14
    ,       SUM(CT.유지고14_14_AMT)       AS 유지고14_14

    --15회차
    ,       SUM(CT.모집고15_15_AMT)       AS 모집고15_15
    ,       SUM(CT.유지고15_15_AMT)       AS 유지고15_15

    --16회차
    ,       SUM(CT.모집고16_16_AMT)       AS 모집고16_16
    ,       SUM(CT.유지고16_16_AMT)       AS 유지고16_16

    --17회차
    ,       SUM(CT.모집고17_17_AMT)       AS 모집고17_17
    ,       SUM(CT.유지고17_17_AMT)       AS 유지고17_17

    --18회차
    ,       SUM(CT.모집고18_18_AMT)       AS 모집고18_18
    ,       SUM(CT.유지고18_18_AMT)       AS 유지고18_18

    --14~18회차
    ,       SUM(CT.모집고14_18_AMT)       AS 모집고14_18
    ,       SUM(CT.유지고14_18_AMT)       AS 유지고14_18

    --2~18회차
    ,       SUM(CT.모집고02_18_AMT)       AS 모집고02_18
    ,       SUM(CT.유지고02_18_AMT)       AS 유지고02_18

	INTO #TEMP_기본자료
										   
    FROM    (							   

            SELECT  본부코드        AS CD_REGION
            ,       MAX(본부명)		AS NM_REGION
            ,       지사코드        AS CD_DIVISION
            ,       MAX(지사명)		AS NM_DIVISION
            ,       지점코드        AS CD_BRANCH
            ,       MAX(지점명)		AS NM_BRANCH
            ,       팀코드          AS CD_TEAM
            ,       MAX(팀명)		AS NM_TEAM
            ,       사원코드        AS NO_EMP
            ,       MAX(사원명)		AS NM_KORNAME
            ,       유지회차        AS 유지회차

            ,       SUM( CASE WHEN 유지회차 = 2 THEN 성립료전체 ELSE 0 END )               AS 모집고02_02_AMT
            ,       SUM( CASE WHEN 유지회차 = 2 THEN 유지료전체 ELSE 0 END )               AS 유지고02_02_AMT
            ,       SUM( CASE WHEN 유지회차 = 3 THEN 성립료전체 ELSE 0 END )               AS 모집고03_03_AMT
            ,       SUM( CASE WHEN 유지회차 = 3 THEN 유지료전체 ELSE 0 END )               AS 유지고03_03_AMT
            ,       SUM( CASE WHEN 유지회차 = 4 THEN 성립료전체 ELSE 0 END )               AS 모집고04_04_AMT
            ,       SUM( CASE WHEN 유지회차 = 4 THEN 유지료전체 ELSE 0 END )               AS 유지고04_04_AMT
            ,       SUM( CASE WHEN 유지회차 = 5 THEN 성립료전체 ELSE 0 END )               AS 모집고05_05_AMT
            ,       SUM( CASE WHEN 유지회차 = 5 THEN 유지료전체 ELSE 0 END )               AS 유지고05_05_AMT
            ,       SUM( CASE WHEN 유지회차 = 6 THEN 성립료전체 ELSE 0 END )               AS 모집고06_06_AMT
            ,       SUM( CASE WHEN 유지회차 = 6 THEN 유지료전체 ELSE 0 END )               AS 유지고06_06_AMT

            ,       SUM( CASE WHEN 유지회차 BETWEEN 2 AND 6 THEN 성립료전체 ELSE 0 END )   AS 모집고02_06_AMT
            ,       SUM( CASE WHEN 유지회차 BETWEEN 2 AND 6 THEN 유지료전체 ELSE 0 END )   AS 유지고02_06_AMT

            ,       SUM( CASE WHEN 유지회차 = 7 THEN 성립료전체 ELSE 0 END )               AS 모집고07_07_AMT
            ,       SUM( CASE WHEN 유지회차 = 7 THEN 유지료전체 ELSE 0 END )               AS 유지고07_07_AMT
            ,       SUM( CASE WHEN 유지회차 = 8 THEN 성립료전체 ELSE 0 END )               AS 모집고08_08_AMT
            ,       SUM( CASE WHEN 유지회차 = 8 THEN 유지료전체 ELSE 0 END )               AS 유지고08_08_AMT
            ,       SUM( CASE WHEN 유지회차 = 9 THEN 성립료전체 ELSE 0 END )               AS 모집고09_09_AMT
            ,       SUM( CASE WHEN 유지회차 = 9 THEN 유지료전체 ELSE 0 END )               AS 유지고09_09_AMT
            ,       SUM( CASE WHEN 유지회차 = 10 THEN 성립료전체 ELSE 0 END )              AS 모집고10_10_AMT
            ,       SUM( CASE WHEN 유지회차 = 10 THEN 유지료전체 ELSE 0 END )              AS 유지고10_10_AMT
            ,       SUM( CASE WHEN 유지회차 = 11 THEN 성립료전체 ELSE 0 END )              AS 모집고11_11_AMT
            ,       SUM( CASE WHEN 유지회차 = 11 THEN 유지료전체 ELSE 0 END )              AS 유지고11_11_AMT
            ,       SUM( CASE WHEN 유지회차 = 12 THEN 성립료전체 ELSE 0 END )              AS 모집고12_12_AMT
            ,       SUM( CASE WHEN 유지회차 = 12 THEN 유지료전체 ELSE 0 END )              AS 유지고12_12_AMT
            ,       SUM( CASE WHEN 유지회차 = 13 THEN 성립료전체 ELSE 0 END )              AS 모집고13_13_AMT
            ,       SUM( CASE WHEN 유지회차 = 13 THEN 유지료전체 ELSE 0 END )              AS 유지고13_13_AMT

            ,       SUM( CASE WHEN 유지회차 BETWEEN 7 AND 13 THEN 성립료전체 ELSE 0 END )  AS 모집고07_13_AMT
            ,       SUM( CASE WHEN 유지회차 BETWEEN 7 AND 13 THEN 유지료전체 ELSE 0 END )  AS 유지고07_13_AMT

            ,       SUM( CASE WHEN 유지회차 BETWEEN 2 AND 13 THEN 성립료전체 ELSE 0 END )  AS 모집고02_13_AMT
            ,       SUM( CASE WHEN 유지회차 BETWEEN 2 AND 13 THEN 유지료전체 ELSE 0 END )  AS 유지고02_13_AMT

            ,       SUM( CASE WHEN 유지회차 = 14 THEN 성립료전체 ELSE 0 END )              AS 모집고14_14_AMT
            ,       SUM( CASE WHEN 유지회차 = 14 THEN 유지료전체 ELSE 0 END )              AS 유지고14_14_AMT
            ,       SUM( CASE WHEN 유지회차 = 15 THEN 성립료전체 ELSE 0 END )              AS 모집고15_15_AMT
            ,       SUM( CASE WHEN 유지회차 = 15 THEN 유지료전체 ELSE 0 END )              AS 유지고15_15_AMT
            ,       SUM( CASE WHEN 유지회차 = 16 THEN 성립료전체 ELSE 0 END )              AS 모집고16_16_AMT
            ,       SUM( CASE WHEN 유지회차 = 16 THEN 유지료전체 ELSE 0 END )              AS 유지고16_16_AMT
            ,       SUM( CASE WHEN 유지회차 = 17 THEN 성립료전체 ELSE 0 END )              AS 모집고17_17_AMT
            ,       SUM( CASE WHEN 유지회차 = 17 THEN 유지료전체 ELSE 0 END )              AS 유지고17_17_AMT
            ,       SUM( CASE WHEN 유지회차 = 18 THEN 성립료전체 ELSE 0 END )              AS 모집고18_18_AMT
            ,       SUM( CASE WHEN 유지회차 = 18 THEN 유지료전체 ELSE 0 END )              AS 유지고18_18_AMT

            ,       SUM( CASE WHEN 유지회차 BETWEEN 14 AND 18 THEN 성립료전체 ELSE 0 END ) AS 모집고14_18_AMT
            ,       SUM( CASE WHEN 유지회차 BETWEEN 14 AND 18 THEN 유지료전체 ELSE 0 END ) AS 유지고14_18_AMT

            ,       SUM( CASE WHEN 유지회차 BETWEEN 2 AND 18 THEN 성립료전체 ELSE 0 END )  AS 모집고02_18_AMT
            ,       SUM( CASE WHEN 유지회차 BETWEEN 2 AND 18 THEN 유지료전체 ELSE 0 END )  AS 유지고02_18_AMT

            FROM    계약마스터_일자별유지내역	WITH(NOLOCK)	
			 
            WHERE	기준년월   BETWEEN LEFT(@시작일자, 6) AND LEFT(@종료일자, 6)
            AND     당월연체구분    = @BASE_GB
            AND     보험료금액구분  = @PREMIUM_GB

            GROUP BY  본부코드, 지사코드, 지점코드, 팀코드, 사원코드, 유지회차 )   AS  CT
	 

	WHERE	CT.CD_REGION <> '0000000010'



    GROUP BY CT.CD_REGION, CT.CD_DIVISION, CT.CD_BRANCH, CT.CD_TEAM, CT.NO_EMP


	
	/************************************************************************************************************************************************************************************
	  1-2. 기본자료 집계....
	*************************************************************************************************************************************************************************************/
	SELECT  --신계약 등록당시 소속으로 2014.01.06
            CASE WHEN U1.CD_DEPT IS NULL THEN J1.CD_DEPT ELSE U1.CD_DEPT END                            AS CD_DEPT
    ,       CASE WHEN U1.BR_TEAMCODE IS NULL THEN J1.BR_TEAMCODE ELSE U1.BR_TEAMCODE END                AS CD_TEAM
    ,       CASE WHEN J1.NO_EMP IS NULL THEN U1.NO_EMP ELSE J1.NO_EMP END                               AS NO_EMP
    ,       CASE WHEN J1.YN_LEASEDISPLAY IS NULL THEN U1.YN_LEASEDISPLAY ELSE J1.YN_LEASEDISPLAY END    AS YN_LEASEDISPLAY

    --특별위촉자, 재적인, 유실적
    ,       CASE WHEN ISNULL(HD.특별위촉여부, 'F') = 'T' THEN 1 ELSE 0 END    AS YN_SPECIAL
    ,       CASE WHEN ISNULL(J1.NO_EMP, '') = '' THEN 0 ELSE 1 END          AS J_MEMBER
    ,       CASE WHEN ISNULL(U1.NO_EMP, '') = '' THEN 0 ELSE 1 END          AS U_MEMBER
    --장기보험
    ,       CURTOT_CNT      =   ISNULL(
                                CM.ISR101_CNT + CM.ISR102_CNT + CM.ISR103_CNT + CM.ISR104_CNT + CM.ISR105_CNT + CM.ISR106_CNT + CM.ISR107_CNT + CM.ISR108_CNT + CM.ISR109_CNT + CM.ISR110_CNT
                            +   CM.ISR111_CNT + CM.ISR112_CNT + CM.ISR113_CNT + CM.ISR114_CNT + CM.ISR115_CNT + CM.ISR116_CNT + CM.ISR117_CNT
                            +   CM.ISR201_CNT + CM.ISR202_CNT + CM.ISR203_CNT + CM.ISR204_CNT + CM.ISR205_CNT + CM.ISR206_CNT + CM.ISR207_CNT + CM.ISR208_CNT + CM.ISR209_CNT + CM.ISR210_CNT
                            +   CM.ISR211_CNT
                            , 0)
	/*
    ,       CURTOT100_CNT   =   ISNULL(
                                CM.ISR101_CNT + CM.ISR102_CNT + CM.ISR103_CNT + CM.ISR104_CNT + CM.ISR105_CNT + CM.ISR106_CNT + CM.ISR107_CNT + CM.ISR108_CNT + CM.ISR109_CNT + CM.ISR110_CNT
                            +   CM.ISR111_CNT + CM.ISR112_CNT + CM.ISR113_CNT + CM.ISR114_CNT + CM.ISR115_CNT + CM.ISR116_CNT + CM.ISR117_CNT
                            , 0)
    ,       CURTOT200_CNT   =   ISNULL(
                                CM.ISR201_CNT + CM.ISR202_CNT + CM.ISR203_CNT + CM.ISR204_CNT + CM.ISR205_CNT + CM.ISR206_CNT + CM.ISR207_CNT + CM.ISR208_CNT + CM.ISR209_CNT + CM.ISR210_CNT
                            +   CM.ISR211_CNT
                            , 0)
    ,       ISNULL(CM.ISR101_CNT, 0)    AS CUR101_CNT
    ,       ISNULL(CM.ISR102_CNT, 0)    AS CUR102_CNT
    ,       ISNULL(CM.ISR103_CNT, 0)    AS CUR103_CNT
    ,       ISNULL(CM.ISR104_CNT, 0)    AS CUR104_CNT
    ,       ISNULL(CM.ISR105_CNT, 0)    AS CUR105_CNT
    ,       ISNULL(CM.ISR106_CNT, 0)    AS CUR106_CNT
    ,       ISNULL(CM.ISR107_CNT, 0)    AS CUR107_CNT
    ,       ISNULL(CM.ISR108_CNT, 0)    AS CUR108_CNT
    ,       ISNULL(CM.ISR109_CNT, 0)    AS CUR109_CNT
    ,       ISNULL(CM.ISR110_CNT, 0)    AS CUR110_CNT
    ,       ISNULL(CM.ISR111_CNT, 0)    AS CUR111_CNT
    ,       ISNULL(CM.ISR112_CNT, 0)    AS CUR112_CNT
    ,       ISNULL(CM.ISR113_CNT, 0)    AS CUR113_CNT
    ,       ISNULL(CM.ISR114_CNT, 0)    AS CUR114_CNT
    ,       ISNULL(CM.ISR115_CNT, 0)    AS CUR115_CNT
    ,       ISNULL(CM.ISR116_CNT, 0)    AS CUR116_CNT
    ,       ISNULL(CM.ISR117_CNT, 0)    AS CUR117_CNT
    ,       ISNULL(CM.ISR201_CNT, 0)    AS CUR201_CNT
    ,       ISNULL(CM.ISR202_CNT, 0)    AS CUR202_CNT
    ,       ISNULL(CM.ISR203_CNT, 0)    AS CUR203_CNT
    ,       ISNULL(CM.ISR204_CNT, 0)    AS CUR204_CNT
    ,       ISNULL(CM.ISR205_CNT, 0)    AS CUR205_CNT
    ,       ISNULL(CM.ISR206_CNT, 0)    AS CUR206_CNT
    ,       ISNULL(CM.ISR207_CNT, 0)    AS CUR207_CNT
    ,       ISNULL(CM.ISR208_CNT, 0)    AS CUR208_CNT
    ,       ISNULL(CM.ISR209_CNT, 0)    AS CUR209_CNT
    ,       ISNULL(CM.ISR210_CNT, 0)    AS CUR210_CNT
    ,       ISNULL(CM.ISR211_CNT, 0)    AS CUR211_CNT
    --보험료
    ,       CURTOT_INS      =   ISNULL(
                                CM.ISR101_INS + CM.ISR102_INS + CM.ISR103_INS + CM.ISR104_INS + CM.ISR105_INS + CM.ISR106_INS + CM.ISR107_INS + CM.ISR108_INS + CM.ISR109_INS + CM.ISR110_INS
                            +   CM.ISR111_INS + CM.ISR112_INS + CM.ISR113_INS + CM.ISR114_INS + CM.ISR115_INS + CM.ISR116_INS + CM.ISR117_INS
                            +   CM.ISR201_INS + CM.ISR202_INS + CM.ISR203_INS + CM.ISR204_INS + CM.ISR205_INS + CM.ISR206_INS + CM.ISR207_INS + CM.ISR208_INS + CM.ISR209_INS + CM.ISR210_INS
                            +   CM.ISR211_INS
                            , 0)
    ,       CURTOT100_INS   =   ISNULL(
                                CM.ISR101_INS + CM.ISR102_INS + CM.ISR103_INS + CM.ISR104_INS + CM.ISR105_INS + CM.ISR106_INS + CM.ISR107_INS + CM.ISR108_INS + CM.ISR109_INS + CM.ISR110_INS
                            +   CM.ISR111_INS + CM.ISR112_INS + CM.ISR113_INS + CM.ISR114_INS + CM.ISR115_INS + CM.ISR116_INS + CM.ISR117_INS
                            , 0)
    ,       CURTOT200_INS   =   ISNULL(
                                CM.ISR201_INS + CM.ISR202_INS + CM.ISR203_INS + CM.ISR204_INS + CM.ISR205_INS + CM.ISR206_INS + CM.ISR207_INS + CM.ISR208_INS + CM.ISR209_INS + CM.ISR210_INS
                            +   CM.ISR211_INS
                            , 0)
    ,       ISNULL(CM.ISR101_INS, 0)    AS CUR101_INS
    ,       ISNULL(CM.ISR102_INS, 0)    AS CUR102_INS
    ,       ISNULL(CM.ISR103_INS, 0)    AS CUR103_INS
    ,       ISNULL(CM.ISR104_INS, 0)    AS CUR104_INS
    ,       ISNULL(CM.ISR105_INS, 0)    AS CUR105_INS
    ,       ISNULL(CM.ISR106_INS, 0)    AS CUR106_INS
    ,       ISNULL(CM.ISR107_INS, 0)    AS CUR107_INS
    ,       ISNULL(CM.ISR108_INS, 0)    AS CUR108_INS
    ,       ISNULL(CM.ISR109_INS, 0)    AS CUR109_INS
    ,       ISNULL(CM.ISR110_INS, 0)    AS CUR110_INS
    ,       ISNULL(CM.ISR111_INS, 0)    AS CUR111_INS
    ,       ISNULL(CM.ISR112_INS, 0)    AS CUR112_INS
    ,       ISNULL(CM.ISR113_INS, 0)    AS CUR113_INS
    ,       ISNULL(CM.ISR114_INS, 0)    AS CUR114_INS
    ,       ISNULL(CM.ISR115_INS, 0)    AS CUR115_INS
    ,       ISNULL(CM.ISR116_INS, 0)    AS CUR116_INS
    ,       ISNULL(CM.ISR117_INS, 0)    AS CUR117_INS
    ,       ISNULL(CM.ISR201_INS, 0)    AS CUR201_INS
    ,       ISNULL(CM.ISR202_INS, 0)    AS CUR202_INS
    ,       ISNULL(CM.ISR203_INS, 0)    AS CUR203_INS
    ,       ISNULL(CM.ISR204_INS, 0)    AS CUR204_INS
    ,       ISNULL(CM.ISR205_INS, 0)    AS CUR205_INS
    ,       ISNULL(CM.ISR206_INS, 0)    AS CUR206_INS
    ,       ISNULL(CM.ISR207_INS, 0)    AS CUR207_INS
    ,       ISNULL(CM.ISR208_INS, 0)    AS CUR208_INS
    ,       ISNULL(CM.ISR209_INS, 0)    AS CUR209_INS
    ,       ISNULL(CM.ISR210_INS, 0)    AS CUR210_INS
    ,       ISNULL(CM.ISR211_INS, 0)    AS CUR211_INS 
	*/
    --월납P
	
    ,       CURTOT_MNAP     =   ISNULL(
                                CM.ISR101_MNAP + CM.ISR102_MNAP + CM.ISR103_MNAP + CM.ISR104_MNAP + CM.ISR105_MNAP + CM.ISR106_MNAP + CM.ISR107_MNAP + CM.ISR108_MNAP + CM.ISR109_MNAP + CM.ISR110_MNAP
                            +   CM.ISR111_MNAP + CM.ISR112_MNAP + CM.ISR113_MNAP + CM.ISR114_MNAP + CM.ISR115_MNAP + CM.ISR116_MNAP + CM.ISR117_MNAP
                            +   CM.ISR201_MNAP + CM.ISR202_MNAP + CM.ISR203_MNAP + CM.ISR204_MNAP + CM.ISR205_MNAP + CM.ISR206_MNAP + CM.ISR207_MNAP + CM.ISR208_MNAP + CM.ISR209_MNAP + CM.ISR210_MNAP
                            +   CM.ISR211_MNAP
                            , 0)
    /*
    ,       CURTOT100_MNAP  =   ISNULL(
                                CM.ISR101_MNAP + CM.ISR102_MNAP + CM.ISR103_MNAP + CM.ISR104_MNAP + CM.ISR105_MNAP + CM.ISR106_MNAP + CM.ISR107_MNAP + CM.ISR108_MNAP + CM.ISR109_MNAP + CM.ISR110_MNAP
                            +   CM.ISR111_MNAP + CM.ISR112_MNAP + CM.ISR113_MNAP + CM.ISR114_MNAP + CM.ISR115_MNAP + CM.ISR116_MNAP + CM.ISR117_MNAP
                            , 0)
    ,       CURTOT200_MNAP  =   ISNULL(
                                CM.ISR201_MNAP + CM.ISR202_MNAP + CM.ISR203_MNAP + CM.ISR204_MNAP + CM.ISR205_MNAP + CM.ISR206_MNAP + CM.ISR207_MNAP + CM.ISR208_MNAP + CM.ISR209_MNAP + CM.ISR210_MNAP
                            +   CM.ISR211_MNAP
                            , 0)
    ,       ISNULL(CM.ISR101_MNAP, 0)   AS CUR101_MNAP
    ,       ISNULL(CM.ISR102_MNAP, 0)   AS CUR102_MNAP
    ,       ISNULL(CM.ISR103_MNAP, 0)   AS CUR103_MNAP
    ,       ISNULL(CM.ISR104_MNAP, 0)   AS CUR104_MNAP
    ,       ISNULL(CM.ISR105_MNAP, 0)   AS CUR105_MNAP
    ,       ISNULL(CM.ISR106_MNAP, 0)   AS CUR106_MNAP
    ,       ISNULL(CM.ISR107_MNAP, 0)   AS CUR107_MNAP
    ,       ISNULL(CM.ISR108_MNAP, 0)   AS CUR108_MNAP
    ,       ISNULL(CM.ISR109_MNAP, 0)   AS CUR109_MNAP
    ,       ISNULL(CM.ISR110_MNAP, 0)   AS CUR110_MNAP
    ,       ISNULL(CM.ISR111_MNAP, 0)   AS CUR111_MNAP
    ,       ISNULL(CM.ISR112_MNAP, 0)   AS CUR112_MNAP
    ,       ISNULL(CM.ISR113_MNAP, 0)   AS CUR113_MNAP
    ,       ISNULL(CM.ISR114_MNAP, 0)   AS CUR114_MNAP
    ,       ISNULL(CM.ISR115_MNAP, 0)   AS CUR115_MNAP
    ,       ISNULL(CM.ISR116_MNAP, 0)   AS CUR116_MNAP
    ,       ISNULL(CM.ISR117_MNAP, 0)   AS CUR117_MNAP
    ,       ISNULL(CM.ISR201_MNAP, 0)   AS CUR201_MNAP
    ,       ISNULL(CM.ISR202_MNAP, 0)   AS CUR202_MNAP
    ,       ISNULL(CM.ISR203_MNAP, 0)   AS CUR203_MNAP
    ,       ISNULL(CM.ISR204_MNAP, 0)   AS CUR204_MNAP
    ,       ISNULL(CM.ISR205_MNAP, 0)   AS CUR205_MNAP
    ,       ISNULL(CM.ISR206_MNAP, 0)   AS CUR206_MNAP
    ,       ISNULL(CM.ISR207_MNAP, 0)   AS CUR207_MNAP
    ,       ISNULL(CM.ISR208_MNAP, 0)   AS CUR208_MNAP
    ,       ISNULL(CM.ISR209_MNAP, 0)   AS CUR209_MNAP
    ,       ISNULL(CM.ISR210_MNAP, 0)   AS CUR210_MNAP
    ,       ISNULL(CM.ISR211_MNAP, 0)   AS CUR211_MNAP
    --월납환산P(비월납)
    ,       CURTOT_BNAP     =   ISNULL(
                                CM.ISR101_BNAP + CM.ISR102_BNAP + CM.ISR103_BNAP + CM.ISR104_BNAP + CM.ISR105_BNAP + CM.ISR106_BNAP + CM.ISR107_BNAP + CM.ISR108_BNAP + CM.ISR109_BNAP + CM.ISR110_BNAP
                            +   CM.ISR111_BNAP + CM.ISR112_BNAP + CM.ISR113_BNAP + CM.ISR114_BNAP + CM.ISR115_BNAP + CM.ISR116_BNAP + CM.ISR117_BNAP
                            +   CM.ISR201_BNAP + CM.ISR202_BNAP + CM.ISR203_BNAP + CM.ISR204_BNAP + CM.ISR205_BNAP + CM.ISR206_BNAP + CM.ISR207_BNAP + CM.ISR208_BNAP + CM.ISR209_BNAP + CM.ISR210_BNAP
                            +   CM.ISR211_BNAP
                            , 0)
    ,       CURTOT100_BNAP  =   ISNULL(
                                CM.ISR101_BNAP + CM.ISR102_BNAP + CM.ISR103_BNAP + CM.ISR104_BNAP + CM.ISR105_BNAP + CM.ISR106_BNAP + CM.ISR107_BNAP + CM.ISR108_BNAP + CM.ISR109_BNAP + CM.ISR110_BNAP
                            +   CM.ISR111_BNAP + CM.ISR112_BNAP + CM.ISR113_BNAP + CM.ISR114_BNAP + CM.ISR115_BNAP + CM.ISR116_BNAP + CM.ISR117_BNAP
                            , 0)
    ,       CURTOT200_BNAP  =   ISNULL(
                                CM.ISR201_BNAP + CM.ISR202_BNAP + CM.ISR203_BNAP + CM.ISR204_BNAP + CM.ISR205_BNAP + CM.ISR206_BNAP + CM.ISR207_BNAP + CM.ISR208_BNAP + CM.ISR209_BNAP + CM.ISR210_BNAP
                            +   CM.ISR211_BNAP
                            , 0)
    ,       ISNULL(CM.ISR101_BNAP, 0)   AS CUR101_BNAP
    ,       ISNULL(CM.ISR102_BNAP, 0)   AS CUR102_BNAP
    ,       ISNULL(CM.ISR103_BNAP, 0)   AS CUR103_BNAP
    ,       ISNULL(CM.ISR104_BNAP, 0)   AS CUR104_BNAP
    ,       ISNULL(CM.ISR105_BNAP, 0)   AS CUR105_BNAP
    ,       ISNULL(CM.ISR106_BNAP, 0)   AS CUR106_BNAP
    ,       ISNULL(CM.ISR107_BNAP, 0)   AS CUR107_BNAP
    ,       ISNULL(CM.ISR108_BNAP, 0)   AS CUR108_BNAP
    ,       ISNULL(CM.ISR109_BNAP, 0)   AS CUR109_BNAP
    ,       ISNULL(CM.ISR110_BNAP, 0)   AS CUR110_BNAP
    ,       ISNULL(CM.ISR111_BNAP, 0)   AS CUR111_BNAP
    ,       ISNULL(CM.ISR112_BNAP, 0)   AS CUR112_BNAP
    ,       ISNULL(CM.ISR113_BNAP, 0)   AS CUR113_BNAP
    ,       ISNULL(CM.ISR114_BNAP, 0)   AS CUR114_BNAP
    ,       ISNULL(CM.ISR115_BNAP, 0)   AS CUR115_BNAP
    ,       ISNULL(CM.ISR116_BNAP, 0)   AS CUR116_BNAP
    ,       ISNULL(CM.ISR117_BNAP, 0)   AS CUR117_BNAP
    ,       ISNULL(CM.ISR201_BNAP, 0)   AS CUR201_BNAP
    ,       ISNULL(CM.ISR202_BNAP, 0)   AS CUR202_BNAP
    ,       ISNULL(CM.ISR203_BNAP, 0)   AS CUR203_BNAP
    ,       ISNULL(CM.ISR204_BNAP, 0)   AS CUR204_BNAP
    ,       ISNULL(CM.ISR205_BNAP, 0)   AS CUR205_BNAP
    ,       ISNULL(CM.ISR206_BNAP, 0)   AS CUR206_BNAP
    ,       ISNULL(CM.ISR207_BNAP, 0)   AS CUR207_BNAP
    ,       ISNULL(CM.ISR208_BNAP, 0)   AS CUR208_BNAP
    ,       ISNULL(CM.ISR209_BNAP, 0)   AS CUR209_BNAP
    ,       ISNULL(CM.ISR210_BNAP, 0)   AS CUR210_BNAP
    ,       ISNULL(CM.ISR211_BNAP, 0)   AS CUR211_BNAP
    --환산성적
    ,       CURTOT_CVTP     =   ISNULL(
                                CM.ISR101_CVTP + CM.ISR102_CVTP + CM.ISR103_CVTP + CM.ISR104_CVTP + CM.ISR105_CVTP + CM.ISR106_CVTP + CM.ISR107_CVTP + CM.ISR108_CVTP + CM.ISR109_CVTP + CM.ISR110_CVTP
                            +   CM.ISR111_CVTP + CM.ISR112_CVTP + CM.ISR113_CVTP + CM.ISR114_CVTP + CM.ISR115_CVTP + CM.ISR116_CVTP + CM.ISR117_CVTP
                            +   CM.ISR201_CVTP + CM.ISR202_CVTP + CM.ISR203_CVTP + CM.ISR204_CVTP + CM.ISR205_CVTP + CM.ISR206_CVTP + CM.ISR207_CVTP + CM.ISR208_CVTP + CM.ISR209_CVTP + CM.ISR210_CVTP
                            +   CM.ISR211_CVTP
                            , 0)
    ,       CURTOT100_CVTP  =   ISNULL(
                                CM.ISR101_CVTP + CM.ISR102_CVTP + CM.ISR103_CVTP + CM.ISR104_CVTP + CM.ISR105_CVTP + CM.ISR106_CVTP + CM.ISR107_CVTP + CM.ISR108_CVTP + CM.ISR109_CVTP + CM.ISR110_CVTP
                            +   CM.ISR111_CVTP + CM.ISR112_CVTP + CM.ISR113_CVTP + CM.ISR114_CVTP + CM.ISR115_CVTP + CM.ISR116_CVTP + CM.ISR117_CVTP
                            , 0)
    ,       CURTOT200_CVTP  =   ISNULL(
                                CM.ISR201_CVTP + CM.ISR202_CVTP + CM.ISR203_CVTP + CM.ISR204_CVTP + CM.ISR205_CVTP + CM.ISR206_CVTP + CM.ISR207_CVTP + CM.ISR208_CVTP + CM.ISR209_CVTP + CM.ISR210_CVTP
                            +   CM.ISR211_CVTP
                            , 0)
    ,       ISNULL(CM.ISR101_CVTP, 0)   AS CUR101_CVTP
    ,       ISNULL(CM.ISR102_CVTP, 0)   AS CUR102_CVTP
    ,       ISNULL(CM.ISR103_CVTP, 0)   AS CUR103_CVTP
    ,       ISNULL(CM.ISR104_CVTP, 0)   AS CUR104_CVTP
    ,       ISNULL(CM.ISR105_CVTP, 0)   AS CUR105_CVTP
    ,       ISNULL(CM.ISR106_CVTP, 0)   AS CUR106_CVTP
    ,       ISNULL(CM.ISR107_CVTP, 0)   AS CUR107_CVTP
    ,       ISNULL(CM.ISR108_CVTP, 0)   AS CUR108_CVTP
    ,       ISNULL(CM.ISR109_CVTP, 0)   AS CUR109_CVTP
    ,       ISNULL(CM.ISR110_CVTP, 0)   AS CUR110_CVTP
    ,       ISNULL(CM.ISR111_CVTP, 0)   AS CUR111_CVTP
    ,       ISNULL(CM.ISR112_CVTP, 0)   AS CUR112_CVTP
    ,       ISNULL(CM.ISR113_CVTP, 0)   AS CUR113_CVTP
    ,       ISNULL(CM.ISR114_CVTP, 0)   AS CUR114_CVTP
    ,       ISNULL(CM.ISR115_CVTP, 0)   AS CUR115_CVTP
    ,       ISNULL(CM.ISR116_CVTP, 0)   AS CUR116_CVTP
    ,       ISNULL(CM.ISR117_CVTP, 0)   AS CUR117_CVTP
    ,       ISNULL(CM.ISR201_CVTP, 0)   AS CUR201_CVTP
    ,       ISNULL(CM.ISR202_CVTP, 0)   AS CUR202_CVTP
    ,       ISNULL(CM.ISR203_CVTP, 0)   AS CUR203_CVTP
    ,       ISNULL(CM.ISR204_CVTP, 0)   AS CUR204_CVTP
    ,       ISNULL(CM.ISR205_CVTP, 0)   AS CUR205_CVTP
    ,       ISNULL(CM.ISR206_CVTP, 0)   AS CUR206_CVTP
    ,       ISNULL(CM.ISR207_CVTP, 0)   AS CUR207_CVTP
    ,       ISNULL(CM.ISR208_CVTP, 0)   AS CUR208_CVTP
    ,       ISNULL(CM.ISR209_CVTP, 0)   AS CUR209_CVTP
    ,       ISNULL(CM.ISR210_CVTP, 0)   AS CUR210_CVTP
    ,       ISNULL(CM.ISR211_CVTP, 0)   AS CUR211_CVTP
	
	*/

	INTO	#TEMP_기본자료2
    FROM    --원수사 등록 FP코드로 재적인 검색
            DBO.[UFN_GET_ENROLLMENT_WITH_사용인코드_ALL](@종료일자) J1 
            FULL JOIN       (
                            --2012.10.31    OH.J.S
                            --당시 소속으로
                            SELECT  NR.모집인사원코드           AS NO_EMP
                            ,       MAX(HM.점포코드)			AS CD_DEPT
                            ,       MAX(HM.팀)					AS BR_TEAMCODE
                            ,       MAX(CASE
                                        WHEN BR.실적포함여부 = 'F'
                                        THEN 'F'
                                        ELSE BR.점포영업유무
                                        END)                    AS YN_LEASEDISPLAY      --영업중인 점포만 보이게 2012.11.14 박종규 차장님
                            FROM    계약_장기신계약업로드               NR  WITH(NOLOCK) --WITH(NOLOCK INDEX=IX_IS_NEWRECEIPTION_DATA1)
									LEFT OUTER JOIN 사원마스터			HM	WITH(NOLOCK)  ON NR.모집인사원코드 IS NOT NULL AND NR.모집인사원코드 = HM.사원코드
                                    LEFT OUTER JOIN 점포마스터          BR  WITH(NOLOCK)  ON  HM.점포코드 = BR.점포코드
                                  
                            WHERE   --OC.BOJONG_CODE IN ('없음','생종','생보','생연','생저','생단','손보','손연','손저','일시','기타')
                                    CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND NR.보종코드 = '일반' THEN '0' ELSE '1' END
                                =   CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND NR.보종코드 = '일반' THEN '1' ELSE '1' END

                            AND     NR.계약일자 BETWEEN  @시작일자 AND @종료일자

                            AND     NR.접수상태 LIKE @실적기준

                            GROUP BY NR.모집인사원코드
                            ) U1
                ON  J1.NO_EMP = U1.NO_EMP
            LEFT OUTER JOIN     (
                            --장기보험
                            SELECT  NR.모집인사원코드                                                                    AS NO_EMP

                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR101' THEN 1 ELSE 0 END), 0)                 AS ISR101_CNT
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR102' THEN 1 ELSE 0 END), 0)                 AS ISR102_CNT
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR103' THEN 1 ELSE 0 END), 0)                 AS ISR103_CNT
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR104' THEN 1 ELSE 0 END), 0)                 AS ISR104_CNT
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR105' THEN 1 ELSE 0 END), 0)                 AS ISR105_CNT
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR106' THEN 1 ELSE 0 END), 0)                 AS ISR106_CNT
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR107' THEN 1 ELSE 0 END), 0)                 AS ISR107_CNT
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR108' THEN 1 ELSE 0 END), 0)                 AS ISR108_CNT
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR109' THEN 1 ELSE 0 END), 0)                 AS ISR109_CNT
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR110' THEN 1 ELSE 0 END), 0)                 AS ISR110_CNT
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR111' THEN 1 ELSE 0 END), 0)                 AS ISR111_CNT
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR112' THEN 1 ELSE 0 END), 0)                 AS ISR112_CNT
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR113' THEN 1 ELSE 0 END), 0)                 AS ISR113_CNT
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR114' THEN 1 ELSE 0 END), 0)                 AS ISR114_CNT
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR115' THEN 1 ELSE 0 END), 0)                 AS ISR115_CNT
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR116' THEN 1 ELSE 0 END), 0)                 AS ISR116_CNT
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR117' THEN 1 ELSE 0 END), 0)                 AS ISR117_CNT
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR201' THEN 1 ELSE 0 END), 0)                 AS ISR201_CNT
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR202' THEN 1 ELSE 0 END), 0)                 AS ISR202_CNT
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR203' THEN 1 ELSE 0 END), 0)                 AS ISR203_CNT
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR204' THEN 1 ELSE 0 END), 0)                 AS ISR204_CNT
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR205' THEN 1 ELSE 0 END), 0)                 AS ISR205_CNT
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR206' THEN 1 ELSE 0 END), 0)                 AS ISR206_CNT
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR207' THEN 1 ELSE 0 END), 0)                 AS ISR207_CNT
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR208' THEN 1 ELSE 0 END), 0)                 AS ISR208_CNT
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR209' THEN 1 ELSE 0 END), 0)                 AS ISR209_CNT
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR210' THEN 1 ELSE 0 END), 0)                 AS ISR210_CNT
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR211' THEN 1 ELSE 0 END), 0)                 AS ISR211_CNT
                           /* --보험료
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR101' THEN CASE WHEN @실적기준 = '정산' THEN NR.원보험료   ELSE NR.원보험료   END ELSE 0 END), 0)    AS ISR101_INS
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR102' THEN CASE WHEN @실적기준 = '정산' THEN NR.원보험료   ELSE NR.원보험료   END ELSE 0 END), 0)    AS ISR102_INS
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR103' THEN CASE WHEN @실적기준 = '정산' THEN NR.원보험료   ELSE NR.원보험료   END ELSE 0 END), 0)    AS ISR103_INS
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR104' THEN CASE WHEN @실적기준 = '정산' THEN NR.원보험료   ELSE NR.원보험료   END ELSE 0 END), 0)    AS ISR104_INS
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR105' THEN CASE WHEN @실적기준 = '정산' THEN NR.원보험료   ELSE NR.원보험료   END ELSE 0 END), 0)    AS ISR105_INS
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR106' THEN CASE WHEN @실적기준 = '정산' THEN NR.원보험료   ELSE NR.원보험료   END ELSE 0 END), 0)    AS ISR106_INS
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR107' THEN CASE WHEN @실적기준 = '정산' THEN NR.원보험료   ELSE NR.원보험료   END ELSE 0 END), 0)    AS ISR107_INS
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR108' THEN CASE WHEN @실적기준 = '정산' THEN NR.원보험료   ELSE NR.원보험료   END ELSE 0 END), 0)    AS ISR108_INS
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR109' THEN CASE WHEN @실적기준 = '정산' THEN NR.원보험료   ELSE NR.원보험료   END ELSE 0 END), 0)    AS ISR109_INS
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR110' THEN CASE WHEN @실적기준 = '정산' THEN NR.원보험료   ELSE NR.원보험료   END ELSE 0 END), 0)    AS ISR110_INS
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR111' THEN CASE WHEN @실적기준 = '정산' THEN NR.원보험료   ELSE NR.원보험료   END ELSE 0 END), 0)    AS ISR111_INS
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR112' THEN CASE WHEN @실적기준 = '정산' THEN NR.원보험료   ELSE NR.원보험료   END ELSE 0 END), 0)    AS ISR112_INS
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR113' THEN CASE WHEN @실적기준 = '정산' THEN NR.원보험료   ELSE NR.원보험료   END ELSE 0 END), 0)    AS ISR113_INS
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR114' THEN CASE WHEN @실적기준 = '정산' THEN NR.원보험료   ELSE NR.원보험료   END ELSE 0 END), 0)    AS ISR114_INS
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR115' THEN CASE WHEN @실적기준 = '정산' THEN NR.원보험료   ELSE NR.원보험료   END ELSE 0 END), 0)    AS ISR115_INS
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR116' THEN CASE WHEN @실적기준 = '정산' THEN NR.원보험료   ELSE NR.원보험료   END ELSE 0 END), 0)    AS ISR116_INS
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR117' THEN CASE WHEN @실적기준 = '정산' THEN NR.원보험료   ELSE NR.원보험료   END ELSE 0 END), 0)    AS ISR117_INS
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR201' THEN CASE WHEN @실적기준 = '정산' THEN NR.원보험료   ELSE NR.원보험료   END ELSE 0 END), 0)    AS ISR201_INS
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR202' THEN CASE WHEN @실적기준 = '정산' THEN NR.원보험료   ELSE NR.원보험료   END ELSE 0 END), 0)    AS ISR202_INS
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR203' THEN CASE WHEN @실적기준 = '정산' THEN NR.원보험료   ELSE NR.원보험료   END ELSE 0 END), 0)    AS ISR203_INS
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR204' THEN CASE WHEN @실적기준 = '정산' THEN NR.원보험료   ELSE NR.원보험료   END ELSE 0 END), 0)    AS ISR204_INS
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR205' THEN CASE WHEN @실적기준 = '정산' THEN NR.원보험료   ELSE NR.원보험료   END ELSE 0 END), 0)    AS ISR205_INS
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR206' THEN CASE WHEN @실적기준 = '정산' THEN NR.원보험료   ELSE NR.원보험료   END ELSE 0 END), 0)    AS ISR206_INS
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR207' THEN CASE WHEN @실적기준 = '정산' THEN NR.원보험료   ELSE NR.원보험료   END ELSE 0 END), 0)    AS ISR207_INS
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR208' THEN CASE WHEN @실적기준 = '정산' THEN NR.원보험료   ELSE NR.원보험료   END ELSE 0 END), 0)    AS ISR208_INS
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR209' THEN CASE WHEN @실적기준 = '정산' THEN NR.원보험료   ELSE NR.원보험료   END ELSE 0 END), 0)    AS ISR209_INS
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR210' THEN CASE WHEN @실적기준 = '정산' THEN NR.원보험료   ELSE NR.원보험료   END ELSE 0 END), 0)    AS ISR210_INS
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR211' THEN CASE WHEN @실적기준 = '정산' THEN NR.원보험료   ELSE NR.원보험료   END ELSE 0 END), 0)    AS ISR211_INS
							*/
                            --월납P
                            ,       ISNULL(SUM(CASE WHEN 보험사코드 = 'ISR101' AND 납입방법 = '월납' THEN 월납P ELSE 0 END), 0)   AS ISR101_MNAP
                            ,       ISNULL(SUM(CASE WHEN 보험사코드 = 'ISR102' AND 납입방법 = '월납' THEN 월납P ELSE 0 END), 0)   AS ISR102_MNAP
                            ,       ISNULL(SUM(CASE WHEN 보험사코드 = 'ISR103' AND 납입방법 = '월납' THEN 월납P ELSE 0 END), 0)   AS ISR103_MNAP
                            ,       ISNULL(SUM(CASE WHEN 보험사코드 = 'ISR104' AND 납입방법 = '월납' THEN 월납P ELSE 0 END), 0)   AS ISR104_MNAP
                            ,       ISNULL(SUM(CASE WHEN 보험사코드 = 'ISR105' AND 납입방법 = '월납' THEN 월납P ELSE 0 END), 0)   AS ISR105_MNAP
                            ,       ISNULL(SUM(CASE WHEN 보험사코드 = 'ISR106' AND 납입방법 = '월납' THEN 월납P ELSE 0 END), 0)   AS ISR106_MNAP
                            ,       ISNULL(SUM(CASE WHEN 보험사코드 = 'ISR107' AND 납입방법 = '월납' THEN 월납P ELSE 0 END), 0)   AS ISR107_MNAP
                            ,       ISNULL(SUM(CASE WHEN 보험사코드 = 'ISR108' AND 납입방법 = '월납' THEN 월납P ELSE 0 END), 0)   AS ISR108_MNAP
                            ,       ISNULL(SUM(CASE WHEN 보험사코드 = 'ISR109' AND 납입방법 = '월납' THEN 월납P ELSE 0 END), 0)   AS ISR109_MNAP
                            ,       ISNULL(SUM(CASE WHEN 보험사코드 = 'ISR110' AND 납입방법 = '월납' THEN 월납P ELSE 0 END), 0)   AS ISR110_MNAP
                            ,       ISNULL(SUM(CASE WHEN 보험사코드 = 'ISR111' AND 납입방법 = '월납' THEN 월납P ELSE 0 END), 0)   AS ISR111_MNAP
                            ,       ISNULL(SUM(CASE WHEN 보험사코드 = 'ISR112' AND 납입방법 = '월납' THEN 월납P ELSE 0 END), 0)   AS ISR112_MNAP
                            ,       ISNULL(SUM(CASE WHEN 보험사코드 = 'ISR113' AND 납입방법 = '월납' THEN 월납P ELSE 0 END), 0)   AS ISR113_MNAP
                            ,       ISNULL(SUM(CASE WHEN 보험사코드 = 'ISR114' AND 납입방법 = '월납' THEN 월납P ELSE 0 END), 0)   AS ISR114_MNAP
                            ,       ISNULL(SUM(CASE WHEN 보험사코드 = 'ISR115' AND 납입방법 = '월납' THEN 월납P ELSE 0 END), 0)   AS ISR115_MNAP
                            ,       ISNULL(SUM(CASE WHEN 보험사코드 = 'ISR116' AND 납입방법 = '월납' THEN 월납P ELSE 0 END), 0)   AS ISR116_MNAP
                            ,       ISNULL(SUM(CASE WHEN 보험사코드 = 'ISR117' AND 납입방법 = '월납' THEN 월납P ELSE 0 END), 0)   AS ISR117_MNAP
                            ,       ISNULL(SUM(CASE WHEN 보험사코드 = 'ISR201' AND 납입방법 = '월납' THEN 월납P ELSE 0 END), 0)   AS ISR201_MNAP
                            ,       ISNULL(SUM(CASE WHEN 보험사코드 = 'ISR202' AND 납입방법 = '월납' THEN 월납P ELSE 0 END), 0)   AS ISR202_MNAP
                            ,       ISNULL(SUM(CASE WHEN 보험사코드 = 'ISR203' AND 납입방법 = '월납' THEN 월납P ELSE 0 END), 0)   AS ISR203_MNAP
                            ,       ISNULL(SUM(CASE WHEN 보험사코드 = 'ISR204' AND 납입방법 = '월납' THEN 월납P ELSE 0 END), 0)   AS ISR204_MNAP
                            ,       ISNULL(SUM(CASE WHEN 보험사코드 = 'ISR205' AND 납입방법 = '월납' THEN 월납P ELSE 0 END), 0)   AS ISR205_MNAP
                            ,       ISNULL(SUM(CASE WHEN 보험사코드 = 'ISR206' AND 납입방법 = '월납' THEN 월납P ELSE 0 END), 0)   AS ISR206_MNAP
                            ,       ISNULL(SUM(CASE WHEN 보험사코드 = 'ISR207' AND 납입방법 = '월납' THEN 월납P ELSE 0 END), 0)   AS ISR207_MNAP
                            ,       ISNULL(SUM(CASE WHEN 보험사코드 = 'ISR208' AND 납입방법 = '월납' THEN 월납P ELSE 0 END), 0)   AS ISR208_MNAP
                            ,       ISNULL(SUM(CASE WHEN 보험사코드 = 'ISR209' AND 납입방법 = '월납' THEN 월납P ELSE 0 END), 0)   AS ISR209_MNAP
                            ,       ISNULL(SUM(CASE WHEN 보험사코드 = 'ISR210' AND 납입방법 = '월납' THEN 월납P ELSE 0 END), 0)   AS ISR210_MNAP
                            ,       ISNULL(SUM(CASE WHEN 보험사코드 = 'ISR211' AND 납입방법 = '월납' THEN 월납P ELSE 0 END), 0)   AS ISR211_MNAP
                           /*
						    --월납P(납방이 연납,3월,6월, 일시납 제외)
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR101' THEN CASE WHEN @실적기준 = '정산' THEN NR.월납P ELSE NR.월납P END ELSE 0 END), 0)  AS ISR101_BNAP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR102' THEN CASE WHEN @실적기준 = '정산' THEN NR.월납P ELSE NR.월납P END ELSE 0 END), 0)  AS ISR102_BNAP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR103' THEN CASE WHEN @실적기준 = '정산' THEN NR.월납P ELSE NR.월납P END ELSE 0 END), 0)  AS ISR103_BNAP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR104' THEN CASE WHEN @실적기준 = '정산' THEN NR.월납P ELSE NR.월납P END ELSE 0 END), 0)  AS ISR104_BNAP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR105' THEN CASE WHEN @실적기준 = '정산' THEN NR.월납P ELSE NR.월납P END ELSE 0 END), 0)  AS ISR105_BNAP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR106' THEN CASE WHEN @실적기준 = '정산' THEN NR.월납P ELSE NR.월납P END ELSE 0 END), 0)  AS ISR106_BNAP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR107' THEN CASE WHEN @실적기준 = '정산' THEN NR.월납P ELSE NR.월납P END ELSE 0 END), 0)  AS ISR107_BNAP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR108' THEN CASE WHEN @실적기준 = '정산' THEN NR.월납P ELSE NR.월납P END ELSE 0 END), 0)  AS ISR108_BNAP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR109' THEN CASE WHEN @실적기준 = '정산' THEN NR.월납P ELSE NR.월납P END ELSE 0 END), 0)  AS ISR109_BNAP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR110' THEN CASE WHEN @실적기준 = '정산' THEN NR.월납P ELSE NR.월납P END ELSE 0 END), 0)  AS ISR110_BNAP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR111' THEN CASE WHEN @실적기준 = '정산' THEN NR.월납P ELSE NR.월납P END ELSE 0 END), 0)  AS ISR111_BNAP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR112' THEN CASE WHEN @실적기준 = '정산' THEN NR.월납P ELSE NR.월납P END ELSE 0 END), 0)  AS ISR112_BNAP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR113' THEN CASE WHEN @실적기준 = '정산' THEN NR.월납P ELSE NR.월납P END ELSE 0 END), 0)  AS ISR113_BNAP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR114' THEN CASE WHEN @실적기준 = '정산' THEN NR.월납P ELSE NR.월납P END ELSE 0 END), 0)  AS ISR114_BNAP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR115' THEN CASE WHEN @실적기준 = '정산' THEN NR.월납P ELSE NR.월납P END ELSE 0 END), 0)  AS ISR115_BNAP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR116' THEN CASE WHEN @실적기준 = '정산' THEN NR.월납P ELSE NR.월납P END ELSE 0 END), 0)  AS ISR116_BNAP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR117' THEN CASE WHEN @실적기준 = '정산' THEN NR.월납P ELSE NR.월납P END ELSE 0 END), 0)  AS ISR117_BNAP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR201' THEN CASE WHEN @실적기준 = '정산' THEN NR.월납P ELSE NR.월납P END ELSE 0 END), 0)  AS ISR201_BNAP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR202' THEN CASE WHEN @실적기준 = '정산' THEN NR.월납P ELSE NR.월납P END ELSE 0 END), 0)  AS ISR202_BNAP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR203' THEN CASE WHEN @실적기준 = '정산' THEN NR.월납P ELSE NR.월납P END ELSE 0 END), 0)  AS ISR203_BNAP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR204' THEN CASE WHEN @실적기준 = '정산' THEN NR.월납P ELSE NR.월납P END ELSE 0 END), 0)  AS ISR204_BNAP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR205' THEN CASE WHEN @실적기준 = '정산' THEN NR.월납P ELSE NR.월납P END ELSE 0 END), 0)  AS ISR205_BNAP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR206' THEN CASE WHEN @실적기준 = '정산' THEN NR.월납P ELSE NR.월납P END ELSE 0 END), 0)  AS ISR206_BNAP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR207' THEN CASE WHEN @실적기준 = '정산' THEN NR.월납P ELSE NR.월납P END ELSE 0 END), 0)  AS ISR207_BNAP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR208' THEN CASE WHEN @실적기준 = '정산' THEN NR.월납P ELSE NR.월납P END ELSE 0 END), 0)  AS ISR208_BNAP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR209' THEN CASE WHEN @실적기준 = '정산' THEN NR.월납P ELSE NR.월납P END ELSE 0 END), 0)  AS ISR209_BNAP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR210' THEN CASE WHEN @실적기준 = '정산' THEN NR.월납P ELSE NR.월납P END ELSE 0 END), 0)  AS ISR210_BNAP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR211' THEN CASE WHEN @실적기준 = '정산' THEN NR.월납P ELSE NR.월납P END ELSE 0 END), 0)  AS ISR211_BNAP
                            --환산성적
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR101' THEN CASE WHEN @실적기준 = '정산' THEN NR.환산보험료	 ELSE NR.환산보험료	 END ELSE 0 END), 0)    AS ISR101_CVTP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR102' THEN CASE WHEN @실적기준 = '정산' THEN NR.환산보험료	 ELSE NR.환산보험료	 END ELSE 0 END), 0)    AS ISR102_CVTP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR103' THEN CASE WHEN @실적기준 = '정산' THEN NR.환산보험료	 ELSE NR.환산보험료	 END ELSE 0 END), 0)    AS ISR103_CVTP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR104' THEN CASE WHEN @실적기준 = '정산' THEN NR.환산보험료	 ELSE NR.환산보험료	 END ELSE 0 END), 0)    AS ISR104_CVTP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR105' THEN CASE WHEN @실적기준 = '정산' THEN NR.환산보험료	 ELSE NR.환산보험료	 END ELSE 0 END), 0)    AS ISR105_CVTP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR106' THEN CASE WHEN @실적기준 = '정산' THEN NR.환산보험료	 ELSE NR.환산보험료	 END ELSE 0 END), 0)    AS ISR106_CVTP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR107' THEN CASE WHEN @실적기준 = '정산' THEN NR.환산보험료	 ELSE NR.환산보험료	 END ELSE 0 END), 0)    AS ISR107_CVTP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR108' THEN CASE WHEN @실적기준 = '정산' THEN NR.환산보험료	 ELSE NR.환산보험료	 END ELSE 0 END), 0)    AS ISR108_CVTP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR109' THEN CASE WHEN @실적기준 = '정산' THEN NR.환산보험료	 ELSE NR.환산보험료	 END ELSE 0 END), 0)    AS ISR109_CVTP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR110' THEN CASE WHEN @실적기준 = '정산' THEN NR.환산보험료	 ELSE NR.환산보험료	 END ELSE 0 END), 0)    AS ISR110_CVTP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR111' THEN CASE WHEN @실적기준 = '정산' THEN NR.환산보험료	 ELSE NR.환산보험료	 END ELSE 0 END), 0)    AS ISR111_CVTP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR112' THEN CASE WHEN @실적기준 = '정산' THEN NR.환산보험료	 ELSE NR.환산보험료	 END ELSE 0 END), 0)    AS ISR112_CVTP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR113' THEN CASE WHEN @실적기준 = '정산' THEN NR.환산보험료	 ELSE NR.환산보험료	 END ELSE 0 END), 0)    AS ISR113_CVTP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR114' THEN CASE WHEN @실적기준 = '정산' THEN NR.환산보험료	 ELSE NR.환산보험료	 END ELSE 0 END), 0)    AS ISR114_CVTP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR115' THEN CASE WHEN @실적기준 = '정산' THEN NR.환산보험료	 ELSE NR.환산보험료	 END ELSE 0 END), 0)    AS ISR115_CVTP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR116' THEN CASE WHEN @실적기준 = '정산' THEN NR.환산보험료	 ELSE NR.환산보험료	 END ELSE 0 END), 0)    AS ISR116_CVTP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR117' THEN CASE WHEN @실적기준 = '정산' THEN NR.환산보험료	 ELSE NR.환산보험료	 END ELSE 0 END), 0)    AS ISR117_CVTP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR201' THEN CASE WHEN @실적기준 = '정산' THEN NR.환산보험료	 ELSE NR.환산보험료	 END ELSE 0 END), 0)    AS ISR201_CVTP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR202' THEN CASE WHEN @실적기준 = '정산' THEN NR.환산보험료	 ELSE NR.환산보험료	 END ELSE 0 END), 0)    AS ISR202_CVTP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR203' THEN CASE WHEN @실적기준 = '정산' THEN NR.환산보험료	 ELSE NR.환산보험료	 END ELSE 0 END), 0)    AS ISR203_CVTP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR204' THEN CASE WHEN @실적기준 = '정산' THEN NR.환산보험료	 ELSE NR.환산보험료	 END ELSE 0 END), 0)    AS ISR204_CVTP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR205' THEN CASE WHEN @실적기준 = '정산' THEN NR.환산보험료	 ELSE NR.환산보험료	 END ELSE 0 END), 0)    AS ISR205_CVTP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR206' THEN CASE WHEN @실적기준 = '정산' THEN NR.환산보험료	 ELSE NR.환산보험료	 END ELSE 0 END), 0)    AS ISR206_CVTP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR207' THEN CASE WHEN @실적기준 = '정산' THEN NR.환산보험료	 ELSE NR.환산보험료	 END ELSE 0 END), 0)    AS ISR207_CVTP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR208' THEN CASE WHEN @실적기준 = '정산' THEN NR.환산보험료	 ELSE NR.환산보험료	 END ELSE 0 END), 0)    AS ISR208_CVTP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR209' THEN CASE WHEN @실적기준 = '정산' THEN NR.환산보험료	 ELSE NR.환산보험료	 END ELSE 0 END), 0)    AS ISR209_CVTP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR210' THEN CASE WHEN @실적기준 = '정산' THEN NR.환산보험료	 ELSE NR.환산보험료	 END ELSE 0 END), 0)    AS ISR210_CVTP
                            ,       ISNULL(SUM(CASE WHEN NR.보험사코드 = 'ISR211' THEN CASE WHEN @실적기준 = '정산' THEN NR.환산보험료	 ELSE NR.환산보험료	 END ELSE 0 END), 0)    AS ISR211_CVTP
                           */
						    FROM    계약_장기신계약업로드               NR  WITH(NOLOCK) 
                                 	
                            WHERE   -- OC.BOJONG_CODE IN ('없음','생종','생보','생연','생저','생단','손보','손연','손저','일시','기타')
									CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND NR.보종코드 = '일반' THEN '0' ELSE '1' END
                                =   CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND NR.보종코드 = '일반' THEN '1' ELSE '1' END

                            AND     NR.접수상태 LIKE @실적기준

							AND		NR.모집인사원코드 IS NOT NULL

							AND     NR.계약일자 BETWEEN @시작일자 AND @종료일자

                            GROUP BY NR.모집인사원코드
                            )   CM ON  CASE WHEN U1.NO_EMP IS NULL THEN J1.NO_EMP ELSE U1.NO_EMP END = CM.NO_EMP
        LEFT OUTER JOIN 사원_상세1  HD  ON  J1.NO_EMP = HD.사원코드
		
		WHERE	CASE WHEN U1.CD_DEPT IS NULL THEN J1.CD_DEPT ELSE U1.CD_DEPT END IS NOT NULL
		AND		ISNULL(HD.특별위촉여부, 'F') = 'T'
		AND		CASE WHEN J1.YN_LEASEDISPLAY IS NULL THEN U1.YN_LEASEDISPLAY ELSE J1.YN_LEASEDISPLAY END = 'T'

 
	/************************************************************************************************************************************************************************************
	  1. 회사계....레벨=0, 순서=0
	*************************************************************************************************************************************************************************************/	
	INSERT INTO #TEMP_최종결과
	SELECT	''				AS 본부	
	,		'회사계'		AS 본부명	
	,		''				AS 지사	
	,		''				AS 지사명	
	,		''				AS 지점	
	,		''				AS 지점명	
	,		''				AS 팀		
	,		''				AS 팀명	
	,		0				AS 레벨	
	,		0				AS 순서	
					 
	,		''				AS 사원코드
	,		''				AS 사원명	

	,		SUM( ISNULL(CT2.CURTOT_CNT  , 0 ) )      AS 업적내역_합산_건
    ,		SUM( ISNULL(CT2.CURTOT_MNAP , 0 ) )      AS 업적내역_합산_월납P

	--,		0				AS 업적내역_월평균_건	
	--,		0				AS 업적내역_월평균_월납P

	,      SUM( ISNULL(CT.모집고02_02 , 0 ) )     AS 모집고02_02
    ,      SUM( ISNULL(CT.유지고02_02 , 0 ) )     AS 유지고02_02
    ,      CASE WHEN SUM( ISNULL(CT.모집고02_02 , 0 ) ) = 0 THEN 0 ELSE ( ( SUM( ISNULL(CT.유지고02_02 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고02_02 , 0 ) ) ) * 100 END AS 유지고02_02_RAT

    ,      SUM( ISNULL(CT.모집고03_03 , 0 ) )     AS 모집고03_03
    ,      SUM( ISNULL(CT.유지고03_03 , 0 ) )     AS 유지고03_03
    ,      CASE WHEN SUM( ISNULL(CT.모집고03_03 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고03_03 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고03_03 , 0 ) ) ) * 100
           END                                      AS 유지고03_03_RAT

    ,      SUM( ISNULL(CT.모집고04_04 , 0 ) )     AS 모집고04_04
    ,      SUM( ISNULL(CT.유지고04_04 , 0 ) )     AS 유지고04_04
    ,      CASE WHEN SUM( ISNULL(CT.모집고04_04 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고04_04 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고04_04 , 0 ) ) ) * 100
           END                                      AS 유지고04_04_RAT

    ,      SUM( ISNULL(CT.모집고05_05 , 0 ) )     AS 모집고05_05
    ,      SUM( ISNULL(CT.유지고05_05 , 0 ) )     AS 유지고05_05
    ,      CASE WHEN SUM( ISNULL(CT.모집고05_05 , 0 ) ) = 0  --tams 유지고05_05로 표시되어있음..
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고05_05 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고05_05 , 0 ) ) ) * 100
           END                                      AS 유지고05_05_RAT

    ,      SUM( ISNULL(CT.모집고06_06, 0 ) )     AS 모집고06_06
    ,      SUM( ISNULL(CT.유지고06_06, 0 ) )     AS 유지고06_06
    ,      CASE WHEN SUM( ISNULL(CT.모집고06_06, 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고06_06, 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고06_06, 0 ) ) ) * 100
           END                                      AS 유지고06_06_RAT

    ,      SUM( ISNULL(CT.모집고02_06 , 0 ) )     AS 모집고02_06
    ,      SUM( ISNULL(CT.유지고02_06 , 0 ) )     AS 유지고02_06
    ,      CASE WHEN SUM( ISNULL(CT.모집고02_06 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고02_06 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고02_06 , 0 ) ) ) * 100
           END                                      AS 유지고02_06_RAT

    ,      SUM( ISNULL(CT.모집고07_07 , 0 ) )     AS 모집고07_07
    ,      SUM( ISNULL(CT.유지고07_07 , 0 ) )     AS 유지고07_07
    ,      CASE WHEN SUM( ISNULL(CT.모집고07_07 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고07_07 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고07_07 , 0 ) ) ) * 100
           END                                      AS 유지고07_07_RAT

    ,      SUM( ISNULL(CT.모집고08_08 , 0 ) )     AS 모집고08_08
    ,      SUM( ISNULL(CT.유지고08_08 , 0 ) )     AS 유지고08_08
    ,      CASE WHEN SUM( ISNULL(CT.모집고08_08 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고08_08 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고08_08 , 0 ) ) ) * 100
           END                                      AS 유지고08_08_RAT

    ,      SUM( ISNULL(CT.모집고09_09 , 0 ) )     AS 모집고09_09
    ,      SUM( ISNULL(CT.유지고09_09 , 0 ) )     AS 유지고09_09
    ,      CASE WHEN SUM( ISNULL(CT.모집고09_09 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고09_09 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고09_09 , 0 ) ) ) * 100
           END                                      AS 유지고09_09_RAT

    ,      SUM( ISNULL(CT.모집고10_10 , 0 ) )     AS 모집고10_10
    ,      SUM( ISNULL(CT.유지고10_10 , 0 ) )     AS 유지고10_10
    ,      CASE WHEN SUM( ISNULL(CT.모집고10_10 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고10_10 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고10_10 , 0 ) ) ) * 100
           END                                      AS 유지고10_10_RAT

    ,      SUM( ISNULL(CT.모집고11_11 , 0 ) )     AS 모집고11_11
    ,      SUM( ISNULL(CT.유지고11_11 , 0 ) )     AS 유지고11_11
    ,      CASE WHEN SUM( ISNULL(CT.모집고11_11 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고11_11 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고11_11 , 0 ) ) ) * 100
           END                                      AS 유지고11_11_RAT

    ,      SUM( ISNULL(CT.모집고12_12 , 0 ) )     AS 모집고12_12
    ,      SUM( ISNULL(CT.유지고12_12 , 0 ) )     AS 유지고12_12
    ,      CASE WHEN SUM( ISNULL(CT.모집고12_12 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고12_12 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고12_12 , 0 ) ) ) * 100
           END                                      AS 유지고12_12_RAT

    ,      SUM( ISNULL(CT.모집고13_13 , 0 ) )     AS 모집고13_13
    ,      SUM( ISNULL(CT.유지고13_13 , 0 ) )     AS 유지고13_13
    ,      CASE WHEN SUM( ISNULL(CT.모집고13_13 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고13_13 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고13_13 , 0 ) ) ) * 100
           END                                      AS 유지고13_13_RAT

    ,      SUM( ISNULL(CT.모집고07_13 , 0 ) )     AS 모집고07_13
    ,      SUM( ISNULL(CT.유지고07_13 , 0 ) )     AS 유지고07_13
    ,      CASE WHEN SUM( ISNULL(CT.모집고07_13 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고07_13 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고07_13 , 0 ) ) ) * 100
           END                                      AS 유지고07_13_RAT

    ,      SUM( ISNULL(CT.모집고02_13 , 0 ) )     AS 모집고02_13
    ,      SUM( ISNULL(CT.유지고02_13 , 0 ) )     AS 유지고02_13
    ,      CASE WHEN SUM( ISNULL(CT.모집고02_13 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고02_13 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고02_13 , 0 ) ) ) * 100
           END                                      AS 유지고02_13_RAT

    ,      SUM( ISNULL(CT.모집고14_14 , 0 ) )     AS 모집고14_14
    ,      SUM( ISNULL(CT.유지고14_14 , 0 ) )     AS 유지고14_14
    ,      CASE WHEN SUM( ISNULL(CT.모집고14_14 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고14_14 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고14_14 , 0 ) ) ) * 100
           END                                      AS 유지고14_14_RAT

    ,      SUM( ISNULL(CT.모집고15_15 , 0 ) )     AS 모집고15_15
    ,      SUM( ISNULL(CT.유지고15_15 , 0 ) )     AS 유지고15_15
    ,      CASE WHEN SUM( ISNULL(CT.모집고15_15 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고15_15 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고15_15 , 0 ) ) ) * 100
           END                                      AS 유지고15_15_RAT

    ,      SUM( ISNULL(CT.모집고16_16 , 0 ) )     AS 모집고16_16
    ,      SUM( ISNULL(CT.유지고16_16 , 0 ) )     AS 유지고16_16
    ,      CASE WHEN SUM( ISNULL(CT.모집고16_16 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고16_16 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고16_16 , 0 ) ) ) * 100
           END                                      AS 유지고16_16_RAT

    ,      SUM( ISNULL(CT.모집고17_17 , 0 ) )     AS 모집고17_17
    ,      SUM( ISNULL(CT.유지고17_17 , 0 ) )     AS 유지고17_17
    ,      CASE WHEN SUM( ISNULL(CT.모집고17_17 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고17_17 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고17_17 , 0 ) ) ) * 100
           END                                      AS 유지고17_17_RAT

    ,      SUM( ISNULL(CT.모집고18_18 , 0 ) )     AS 모집고18_18
    ,      SUM( ISNULL(CT.유지고18_18 , 0 ) )     AS 유지고18_18
    ,      CASE WHEN SUM( ISNULL(CT.모집고18_18 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고18_18 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고18_18 , 0 ) ) ) * 100
           END                                      AS 유지고18_18_RAT

    ,      SUM( ISNULL(CT.모집고14_18 , 0 ) )     AS 모집고14_18
    ,      SUM( ISNULL(CT.유지고14_18 , 0 ) )     AS 유지고14_18
    ,      CASE WHEN SUM( ISNULL(CT.모집고14_18 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고14_18 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고14_18 , 0 ) ) ) * 100
           END                                      AS 유지고14_18_RAT

    ,      SUM( ISNULL(CT.모집고02_18 , 0 ) )     AS 모집고02_18
    ,      SUM( ISNULL(CT.유지고02_18 , 0 ) )     AS 유지고02_18
    ,      CASE WHEN SUM( ISNULL(CT.모집고02_18 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고02_18 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고02_18 , 0 ) ) ) * 100
           END                                      AS 유지고02_18_RAT

 
	FROM	#TEMP_기본자료 CT 
			LEFT OUTER JOIN #TEMP_기본자료2 CT2	ON  CT.사원코드  = CT2.NO_EMP  
			 
	/************************************************************************************************************************************************************************************
	  2. 본부계....레벨 = 1
	*************************************************************************************************************************************************************************************/			
	INSERT INTO #TEMP_최종결과
	SELECT	CT.본부			AS 본부	
	,		CT.본부명		AS 본부명	
	,		''				AS 지사	
	,		''				AS 지사명	
	,		''				AS 지점	
	,		''				AS 지점명	
	,		''				AS 팀		
	,		''				AS 팀명	
	,		1				AS 레벨	
	,		0				AS 순서	
					 
	,		''				AS 사원코드
	,		''				AS 사원명	

	,		SUM( ISNULL(CT2.CURTOT_CNT  , 0 ) )      AS 업적내역_합산_건
    ,		SUM( ISNULL(CT2.CURTOT_MNAP , 0 ) )      AS 업적내역_합산_월납P

	--,		0				AS 업적내역_월평균_건	
	--,		0				AS 업적내역_월평균_월납P

	,      SUM( ISNULL(CT.모집고02_02 , 0 ) )     AS 모집고02_02
    ,      SUM( ISNULL(CT.유지고02_02 , 0 ) )     AS 유지고02_02
    ,      CASE WHEN SUM( ISNULL(CT.모집고02_02 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고02_02 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고02_02 , 0 ) ) ) * 100
           END                                      AS 유지고02_02_RAT

    ,      SUM( ISNULL(CT.모집고03_03 , 0 ) )     AS 모집고03_03
    ,      SUM( ISNULL(CT.유지고03_03 , 0 ) )     AS 유지고03_03
    ,      CASE WHEN SUM( ISNULL(CT.모집고03_03 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고03_03 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고03_03 , 0 ) ) ) * 100
           END                                      AS 유지고03_03_RAT

    ,      SUM( ISNULL(CT.모집고04_04 , 0 ) )     AS 모집고04_04
    ,      SUM( ISNULL(CT.유지고04_04 , 0 ) )     AS 유지고04_04
    ,      CASE WHEN SUM( ISNULL(CT.모집고04_04 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고04_04 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고04_04 , 0 ) ) ) * 100
           END                                      AS 유지고04_04_RAT

    ,      SUM( ISNULL(CT.모집고05_05 , 0 ) )     AS 모집고05_05
    ,      SUM( ISNULL(CT.유지고05_05 , 0 ) )     AS 유지고05_05
    ,      CASE WHEN SUM( ISNULL(CT.모집고05_05 , 0 ) ) = 0  --tams 유지고05_05로 표시되어있음..
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고05_05 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고05_05 , 0 ) ) ) * 100
           END                                      AS 유지고05_05_RAT

    ,      SUM( ISNULL(CT.모집고06_06, 0 ) )     AS 모집고06_06
    ,      SUM( ISNULL(CT.유지고06_06, 0 ) )     AS 유지고06_06
    ,      CASE WHEN SUM( ISNULL(CT.모집고06_06, 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고06_06, 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고06_06, 0 ) ) ) * 100
           END                                      AS 유지고06_06_RAT

    ,      SUM( ISNULL(CT.모집고02_06 , 0 ) )     AS 모집고02_06
    ,      SUM( ISNULL(CT.유지고02_06 , 0 ) )     AS 유지고02_06
    ,      CASE WHEN SUM( ISNULL(CT.모집고02_06 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고02_06 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고02_06 , 0 ) ) ) * 100
           END                                      AS 유지고02_06_RAT

    ,      SUM( ISNULL(CT.모집고07_07 , 0 ) )     AS 모집고07_07
    ,      SUM( ISNULL(CT.유지고07_07 , 0 ) )     AS 유지고07_07
    ,      CASE WHEN SUM( ISNULL(CT.모집고07_07 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고07_07 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고07_07 , 0 ) ) ) * 100
           END                                      AS 유지고07_07_RAT

    ,      SUM( ISNULL(CT.모집고08_08 , 0 ) )     AS 모집고08_08
    ,      SUM( ISNULL(CT.유지고08_08 , 0 ) )     AS 유지고08_08
    ,      CASE WHEN SUM( ISNULL(CT.모집고08_08 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고08_08 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고08_08 , 0 ) ) ) * 100
           END                                      AS 유지고08_08_RAT

    ,      SUM( ISNULL(CT.모집고09_09 , 0 ) )     AS 모집고09_09
    ,      SUM( ISNULL(CT.유지고09_09 , 0 ) )     AS 유지고09_09
    ,      CASE WHEN SUM( ISNULL(CT.모집고09_09 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고09_09 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고09_09 , 0 ) ) ) * 100
           END                                      AS 유지고09_09_RAT

    ,      SUM( ISNULL(CT.모집고10_10 , 0 ) )     AS 모집고10_10
    ,      SUM( ISNULL(CT.유지고10_10 , 0 ) )     AS 유지고10_10
    ,      CASE WHEN SUM( ISNULL(CT.모집고10_10 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고10_10 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고10_10 , 0 ) ) ) * 100
           END                                      AS 유지고10_10_RAT

    ,      SUM( ISNULL(CT.모집고11_11 , 0 ) )     AS 모집고11_11
    ,      SUM( ISNULL(CT.유지고11_11 , 0 ) )     AS 유지고11_11
    ,      CASE WHEN SUM( ISNULL(CT.모집고11_11 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고11_11 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고11_11 , 0 ) ) ) * 100
           END                                      AS 유지고11_11_RAT

    ,      SUM( ISNULL(CT.모집고12_12 , 0 ) )     AS 모집고12_12
    ,      SUM( ISNULL(CT.유지고12_12 , 0 ) )     AS 유지고12_12
    ,      CASE WHEN SUM( ISNULL(CT.모집고12_12 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고12_12 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고12_12 , 0 ) ) ) * 100
           END                                      AS 유지고12_12_RAT

    ,      SUM( ISNULL(CT.모집고13_13 , 0 ) )     AS 모집고13_13
    ,      SUM( ISNULL(CT.유지고13_13 , 0 ) )     AS 유지고13_13
    ,      CASE WHEN SUM( ISNULL(CT.모집고13_13 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고13_13 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고13_13 , 0 ) ) ) * 100
           END                                      AS 유지고13_13_RAT

    ,      SUM( ISNULL(CT.모집고07_13 , 0 ) )     AS 모집고07_13
    ,      SUM( ISNULL(CT.유지고07_13 , 0 ) )     AS 유지고07_13
    ,      CASE WHEN SUM( ISNULL(CT.모집고07_13 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고07_13 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고07_13 , 0 ) ) ) * 100
           END                                      AS 유지고07_13_RAT

    ,      SUM( ISNULL(CT.모집고02_13 , 0 ) )     AS 모집고02_13
    ,      SUM( ISNULL(CT.유지고02_13 , 0 ) )     AS 유지고02_13
    ,      CASE WHEN SUM( ISNULL(CT.모집고02_13 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고02_13 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고02_13 , 0 ) ) ) * 100
           END                                      AS 유지고02_13_RAT

    ,      SUM( ISNULL(CT.모집고14_14 , 0 ) )     AS 모집고14_14
    ,      SUM( ISNULL(CT.유지고14_14 , 0 ) )     AS 유지고14_14
    ,      CASE WHEN SUM( ISNULL(CT.모집고14_14 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고14_14 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고14_14 , 0 ) ) ) * 100
           END                                      AS 유지고14_14_RAT

    ,      SUM( ISNULL(CT.모집고15_15 , 0 ) )     AS 모집고15_15
    ,      SUM( ISNULL(CT.유지고15_15 , 0 ) )     AS 유지고15_15
    ,      CASE WHEN SUM( ISNULL(CT.모집고15_15 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고15_15 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고15_15 , 0 ) ) ) * 100
           END                                      AS 유지고15_15_RAT

    ,      SUM( ISNULL(CT.모집고16_16 , 0 ) )     AS 모집고16_16
    ,      SUM( ISNULL(CT.유지고16_16 , 0 ) )     AS 유지고16_16
    ,      CASE WHEN SUM( ISNULL(CT.모집고16_16 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고16_16 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고16_16 , 0 ) ) ) * 100
           END                                      AS 유지고16_16_RAT

    ,      SUM( ISNULL(CT.모집고17_17 , 0 ) )     AS 모집고17_17
    ,      SUM( ISNULL(CT.유지고17_17 , 0 ) )     AS 유지고17_17
    ,      CASE WHEN SUM( ISNULL(CT.모집고17_17 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고17_17 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고17_17 , 0 ) ) ) * 100
           END                                      AS 유지고17_17_RAT

    ,      SUM( ISNULL(CT.모집고18_18 , 0 ) )     AS 모집고18_18
    ,      SUM( ISNULL(CT.유지고18_18 , 0 ) )     AS 유지고18_18
    ,      CASE WHEN SUM( ISNULL(CT.모집고18_18 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고18_18 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고18_18 , 0 ) ) ) * 100
           END                                      AS 유지고18_18_RAT

    ,      SUM( ISNULL(CT.모집고14_18 , 0 ) )     AS 모집고14_18
    ,      SUM( ISNULL(CT.유지고14_18 , 0 ) )     AS 유지고14_18
    ,      CASE WHEN SUM( ISNULL(CT.모집고14_18 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고14_18 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고14_18 , 0 ) ) ) * 100
           END                                      AS 유지고14_18_RAT

    ,      SUM( ISNULL(CT.모집고02_18 , 0 ) )     AS 모집고02_18
    ,      SUM( ISNULL(CT.유지고02_18 , 0 ) )     AS 유지고02_18
    ,      CASE WHEN SUM( ISNULL(CT.모집고02_18 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고02_18 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고02_18 , 0 ) ) ) * 100
           END                                      AS 유지고02_18_RAT

 
	FROM	#TEMP_기본자료 CT 
			LEFT OUTER JOIN #TEMP_기본자료2 CT2	ON  CT.사원코드  = CT2.NO_EMP  
	
	WHERE	CT.본부  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 본부 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'
	
	GROUP BY CT.본부, CT.본부명--, CT.지사, CT.지사명, CT.지점, CT.지점명, CT.팀, CT.팀명	


	-- 합계로 만든 본부 순서값 셋팅
	UPDATE	A
	SET		A.순서 = B.순서3 
	FROM	#TEMP_최종결과 A, 점포마스터 B
	WHERE	A.본부 = B.점포코드 
	AND		A.지사 = '' AND A.지점 ='' AND A.레벨 = 1 AND A.순서 = 0
 

	/************************************************************************************************************************************************************************************
	  2. 지사계....레벨 = 2
	*************************************************************************************************************************************************************************************/			
	INSERT INTO #TEMP_최종결과
	SELECT	CT.본부			AS 본부	
	,		CT.본부명		AS 본부명	
	,		CT.지사			AS 지사	
	,		CT.지사명		AS 지사명	
	,		''				AS 지점	
	,		''				AS 지점명	
	,		''				AS 팀		
	,		''				AS 팀명	
	,		2				AS 레벨	
	,		0				AS 순서	
					 
	,		''				AS 사원코드
	,		''				AS 사원명	

	,		SUM( ISNULL( CT2.CURTOT_CNT , 0 )  )     AS 업적내역_합산_건
    ,		SUM( ISNULL( CT2.CURTOT_MNAP, 0 )  )     AS 업적내역_합산_월납P

	--,		0				AS 업적내역_월평균_건	
	--,		0				AS 업적내역_월평균_월납P

	,      SUM( ISNULL(CT.모집고02_02 , 0 ) )     AS 모집고02_02
    ,      SUM( ISNULL(CT.유지고02_02 , 0 ) )     AS 유지고02_02
    ,      CASE WHEN SUM( ISNULL(CT.모집고02_02 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고02_02 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고02_02 , 0 ) ) ) * 100
           END                                      AS 유지고02_02_RAT

    ,      SUM( ISNULL(CT.모집고03_03 , 0 ) )     AS 모집고03_03
    ,      SUM( ISNULL(CT.유지고03_03 , 0 ) )     AS 유지고03_03
    ,      CASE WHEN SUM( ISNULL(CT.모집고03_03 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고03_03 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고03_03 , 0 ) ) ) * 100
           END                                      AS 유지고03_03_RAT

    ,      SUM( ISNULL(CT.모집고04_04 , 0 ) )     AS 모집고04_04
    ,      SUM( ISNULL(CT.유지고04_04 , 0 ) )     AS 유지고04_04
    ,      CASE WHEN SUM( ISNULL(CT.모집고04_04 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고04_04 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고04_04 , 0 ) ) ) * 100
           END                                      AS 유지고04_04_RAT

    ,      SUM( ISNULL(CT.모집고05_05 , 0 ) )     AS 모집고05_05
    ,      SUM( ISNULL(CT.유지고05_05 , 0 ) )     AS 유지고05_05
    ,      CASE WHEN SUM( ISNULL(CT.모집고05_05 , 0 ) ) = 0  --tams 유지고05_05로 표시되어있음..
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고05_05 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고05_05 , 0 ) ) ) * 100
           END                                      AS 유지고05_05_RAT

    ,      SUM( ISNULL(CT.모집고06_06, 0 ) )     AS 모집고06_06
    ,      SUM( ISNULL(CT.유지고06_06, 0 ) )     AS 유지고06_06
    ,      CASE WHEN SUM( ISNULL(CT.모집고06_06, 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고06_06, 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고06_06, 0 ) ) ) * 100
           END                                      AS 유지고06_06_RAT

    ,      SUM( ISNULL(CT.모집고02_06 , 0 ) )     AS 모집고02_06
    ,      SUM( ISNULL(CT.유지고02_06 , 0 ) )     AS 유지고02_06
    ,      CASE WHEN SUM( ISNULL(CT.모집고02_06 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고02_06 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고02_06 , 0 ) ) ) * 100
           END                                      AS 유지고02_06_RAT

    ,      SUM( ISNULL(CT.모집고07_07 , 0 ) )     AS 모집고07_07
    ,      SUM( ISNULL(CT.유지고07_07 , 0 ) )     AS 유지고07_07
    ,      CASE WHEN SUM( ISNULL(CT.모집고07_07 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고07_07 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고07_07 , 0 ) ) ) * 100
           END                                      AS 유지고07_07_RAT

    ,      SUM( ISNULL(CT.모집고08_08 , 0 ) )     AS 모집고08_08
    ,      SUM( ISNULL(CT.유지고08_08 , 0 ) )     AS 유지고08_08
    ,      CASE WHEN SUM( ISNULL(CT.모집고08_08 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고08_08 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고08_08 , 0 ) ) ) * 100
           END                                      AS 유지고08_08_RAT

    ,      SUM( ISNULL(CT.모집고09_09 , 0 ) )     AS 모집고09_09
    ,      SUM( ISNULL(CT.유지고09_09 , 0 ) )     AS 유지고09_09
    ,      CASE WHEN SUM( ISNULL(CT.모집고09_09 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고09_09 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고09_09 , 0 ) ) ) * 100
           END                                      AS 유지고09_09_RAT

    ,      SUM( ISNULL(CT.모집고10_10 , 0 ) )     AS 모집고10_10
    ,      SUM( ISNULL(CT.유지고10_10 , 0 ) )     AS 유지고10_10
    ,      CASE WHEN SUM( ISNULL(CT.모집고10_10 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고10_10 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고10_10 , 0 ) ) ) * 100
           END                                      AS 유지고10_10_RAT

    ,      SUM( ISNULL(CT.모집고11_11 , 0 ) )     AS 모집고11_11
    ,      SUM( ISNULL(CT.유지고11_11 , 0 ) )     AS 유지고11_11
    ,      CASE WHEN SUM( ISNULL(CT.모집고11_11 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고11_11 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고11_11 , 0 ) ) ) * 100
           END                                      AS 유지고11_11_RAT

    ,      SUM( ISNULL(CT.모집고12_12 , 0 ) )     AS 모집고12_12
    ,      SUM( ISNULL(CT.유지고12_12 , 0 ) )     AS 유지고12_12
    ,      CASE WHEN SUM( ISNULL(CT.모집고12_12 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고12_12 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고12_12 , 0 ) ) ) * 100
           END                                      AS 유지고12_12_RAT

    ,      SUM( ISNULL(CT.모집고13_13 , 0 ) )     AS 모집고13_13
    ,      SUM( ISNULL(CT.유지고13_13 , 0 ) )     AS 유지고13_13
    ,      CASE WHEN SUM( ISNULL(CT.모집고13_13 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고13_13 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고13_13 , 0 ) ) ) * 100
           END                                      AS 유지고13_13_RAT

    ,      SUM( ISNULL(CT.모집고07_13 , 0 ) )     AS 모집고07_13
    ,      SUM( ISNULL(CT.유지고07_13 , 0 ) )     AS 유지고07_13
    ,      CASE WHEN SUM( ISNULL(CT.모집고07_13 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고07_13 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고07_13 , 0 ) ) ) * 100
           END                                      AS 유지고07_13_RAT

    ,      SUM( ISNULL(CT.모집고02_13 , 0 ) )     AS 모집고02_13
    ,      SUM( ISNULL(CT.유지고02_13 , 0 ) )     AS 유지고02_13
    ,      CASE WHEN SUM( ISNULL(CT.모집고02_13 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고02_13 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고02_13 , 0 ) ) ) * 100
           END                                      AS 유지고02_13_RAT

    ,      SUM( ISNULL(CT.모집고14_14 , 0 ) )     AS 모집고14_14
    ,      SUM( ISNULL(CT.유지고14_14 , 0 ) )     AS 유지고14_14
    ,      CASE WHEN SUM( ISNULL(CT.모집고14_14 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고14_14 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고14_14 , 0 ) ) ) * 100
           END                                      AS 유지고14_14_RAT

    ,      SUM( ISNULL(CT.모집고15_15 , 0 ) )     AS 모집고15_15
    ,      SUM( ISNULL(CT.유지고15_15 , 0 ) )     AS 유지고15_15
    ,      CASE WHEN SUM( ISNULL(CT.모집고15_15 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고15_15 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고15_15 , 0 ) ) ) * 100
           END                                      AS 유지고15_15_RAT

    ,      SUM( ISNULL(CT.모집고16_16 , 0 ) )     AS 모집고16_16
    ,      SUM( ISNULL(CT.유지고16_16 , 0 ) )     AS 유지고16_16
    ,      CASE WHEN SUM( ISNULL(CT.모집고16_16 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고16_16 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고16_16 , 0 ) ) ) * 100
           END                                      AS 유지고16_16_RAT

    ,      SUM( ISNULL(CT.모집고17_17 , 0 ) )     AS 모집고17_17
    ,      SUM( ISNULL(CT.유지고17_17 , 0 ) )     AS 유지고17_17
    ,      CASE WHEN SUM( ISNULL(CT.모집고17_17 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고17_17 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고17_17 , 0 ) ) ) * 100
           END                                      AS 유지고17_17_RAT

    ,      SUM( ISNULL(CT.모집고18_18 , 0 ) )     AS 모집고18_18
    ,      SUM( ISNULL(CT.유지고18_18 , 0 ) )     AS 유지고18_18
    ,      CASE WHEN SUM( ISNULL(CT.모집고18_18 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고18_18 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고18_18 , 0 ) ) ) * 100
           END                                      AS 유지고18_18_RAT

    ,      SUM( ISNULL(CT.모집고14_18 , 0 ) )     AS 모집고14_18
    ,      SUM( ISNULL(CT.유지고14_18 , 0 ) )     AS 유지고14_18
    ,      CASE WHEN SUM( ISNULL(CT.모집고14_18 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고14_18 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고14_18 , 0 ) ) ) * 100
           END                                      AS 유지고14_18_RAT

    ,      SUM( ISNULL(CT.모집고02_18 , 0 ) )     AS 모집고02_18
    ,      SUM( ISNULL(CT.유지고02_18 , 0 ) )     AS 유지고02_18
    ,      CASE WHEN SUM( ISNULL(CT.모집고02_18 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고02_18 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고02_18 , 0 ) ) ) * 100
           END                                      AS 유지고02_18_RAT

 
	FROM	#TEMP_기본자료 CT 
			LEFT OUTER JOIN #TEMP_기본자료2 CT2	ON  CT.사원코드  = CT2.NO_EMP 

	WHERE	CT.본부  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 본부 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'
	AND		CT.지사  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 지사 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'

	group by CT.본부, CT.본부명, CT.지사, CT.지사명

	-- 합계로 만든 본부 순서값 셋팅
	UPDATE	A
	SET		A.순서 = B.순서3 
	FROM	#TEMP_최종결과 A, 점포마스터 B
	WHERE	A.지사 = B.점포코드 
	AND		A.지점 ='' AND A.레벨 = 2 AND A.순서 = 0
	

	/************************************************************************************************************************************************************************************
	  2. 지점계....레벨 = 3
	*************************************************************************************************************************************************************************************/			
	INSERT INTO #TEMP_최종결과
	SELECT  CT.본부			AS 본부	
	,		CT.본부명		AS 본부명	
	,		CT.지사			AS 지사	
	,		CT.지사명			AS 지사명	
	,		CT.지점			AS 지점	
	,		CT.지점명			AS 지점명	
	,		''				AS 팀		
	,		''				AS 팀명	
	,		3				AS 레벨	
	,		0				AS 순서	
					 
	,		''				AS 사원코드
	,		''				AS 사원명	

	,		SUM( ISNULL(CT2.CURTOT_CNT  , 0 ) )      AS 업적내역_합산_건
    ,		SUM( ISNULL(CT2.CURTOT_MNAP , 0 ) )      AS 업적내역_합산_월납P

	--,		0				AS 업적내역_월평균_건	
	--,		0				AS 업적내역_월평균_월납P

	,      SUM( ISNULL(CT.모집고02_02 , 0 ) )     AS 모집고02_02
    ,      SUM( ISNULL(CT.유지고02_02 , 0 ) )     AS 유지고02_02
    ,      CASE WHEN SUM( ISNULL(CT.모집고02_02 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고02_02 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고02_02 , 0 ) ) ) * 100
           END                                      AS 유지고02_02_RAT

    ,      SUM( ISNULL(CT.모집고03_03 , 0 ) )     AS 모집고03_03
    ,      SUM( ISNULL(CT.유지고03_03 , 0 ) )     AS 유지고03_03
    ,      CASE WHEN SUM( ISNULL(CT.모집고03_03 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고03_03 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고03_03 , 0 ) ) ) * 100
           END                                      AS 유지고03_03_RAT

    ,      SUM( ISNULL(CT.모집고04_04 , 0 ) )     AS 모집고04_04
    ,      SUM( ISNULL(CT.유지고04_04 , 0 ) )     AS 유지고04_04
    ,      CASE WHEN SUM( ISNULL(CT.모집고04_04 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고04_04 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고04_04 , 0 ) ) ) * 100
           END                                      AS 유지고04_04_RAT

    ,      SUM( ISNULL(CT.모집고05_05 , 0 ) )     AS 모집고05_05
    ,      SUM( ISNULL(CT.유지고05_05 , 0 ) )     AS 유지고05_05
    ,      CASE WHEN SUM( ISNULL(CT.모집고05_05 , 0 ) ) = 0  --tams 유지고05_05로 표시되어있음..
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고05_05 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고05_05 , 0 ) ) ) * 100
           END                                      AS 유지고05_05_RAT

    ,      SUM( ISNULL(CT.모집고06_06, 0 ) )     AS 모집고06_06
    ,      SUM( ISNULL(CT.유지고06_06, 0 ) )     AS 유지고06_06
    ,      CASE WHEN SUM( ISNULL(CT.모집고06_06, 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고06_06, 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고06_06, 0 ) ) ) * 100
           END                                      AS 유지고06_06_RAT

    ,      SUM( ISNULL(CT.모집고02_06 , 0 ) )     AS 모집고02_06
    ,      SUM( ISNULL(CT.유지고02_06 , 0 ) )     AS 유지고02_06
    ,      CASE WHEN SUM( ISNULL(CT.모집고02_06 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고02_06 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고02_06 , 0 ) ) ) * 100
           END                                      AS 유지고02_06_RAT

    ,      SUM( ISNULL(CT.모집고07_07 , 0 ) )     AS 모집고07_07
    ,      SUM( ISNULL(CT.유지고07_07 , 0 ) )     AS 유지고07_07
    ,      CASE WHEN SUM( ISNULL(CT.모집고07_07 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고07_07 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고07_07 , 0 ) ) ) * 100
           END                                      AS 유지고07_07_RAT

    ,      SUM( ISNULL(CT.모집고08_08 , 0 ) )     AS 모집고08_08
    ,      SUM( ISNULL(CT.유지고08_08 , 0 ) )     AS 유지고08_08
    ,      CASE WHEN SUM( ISNULL(CT.모집고08_08 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고08_08 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고08_08 , 0 ) ) ) * 100
           END                                      AS 유지고08_08_RAT

    ,      SUM( ISNULL(CT.모집고09_09 , 0 ) )     AS 모집고09_09
    ,      SUM( ISNULL(CT.유지고09_09 , 0 ) )     AS 유지고09_09
    ,      CASE WHEN SUM( ISNULL(CT.모집고09_09 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고09_09 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고09_09 , 0 ) ) ) * 100
           END                                      AS 유지고09_09_RAT

    ,      SUM( ISNULL(CT.모집고10_10 , 0 ) )     AS 모집고10_10
    ,      SUM( ISNULL(CT.유지고10_10 , 0 ) )     AS 유지고10_10
    ,      CASE WHEN SUM( ISNULL(CT.모집고10_10 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고10_10 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고10_10 , 0 ) ) ) * 100
           END                                      AS 유지고10_10_RAT

    ,      SUM( ISNULL(CT.모집고11_11 , 0 ) )     AS 모집고11_11
    ,      SUM( ISNULL(CT.유지고11_11 , 0 ) )     AS 유지고11_11
    ,      CASE WHEN SUM( ISNULL(CT.모집고11_11 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고11_11 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고11_11 , 0 ) ) ) * 100
           END                                      AS 유지고11_11_RAT

    ,      SUM( ISNULL(CT.모집고12_12 , 0 ) )     AS 모집고12_12
    ,      SUM( ISNULL(CT.유지고12_12 , 0 ) )     AS 유지고12_12
    ,      CASE WHEN SUM( ISNULL(CT.모집고12_12 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고12_12 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고12_12 , 0 ) ) ) * 100
           END                                      AS 유지고12_12_RAT

    ,      SUM( ISNULL(CT.모집고13_13 , 0 ) )     AS 모집고13_13
    ,      SUM( ISNULL(CT.유지고13_13 , 0 ) )     AS 유지고13_13
    ,      CASE WHEN SUM( ISNULL(CT.모집고13_13 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고13_13 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고13_13 , 0 ) ) ) * 100
           END                                      AS 유지고13_13_RAT

    ,      SUM( ISNULL(CT.모집고07_13 , 0 ) )     AS 모집고07_13
    ,      SUM( ISNULL(CT.유지고07_13 , 0 ) )     AS 유지고07_13
    ,      CASE WHEN SUM( ISNULL(CT.모집고07_13 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고07_13 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고07_13 , 0 ) ) ) * 100
           END                                      AS 유지고07_13_RAT

    ,      SUM( ISNULL(CT.모집고02_13 , 0 ) )     AS 모집고02_13
    ,      SUM( ISNULL(CT.유지고02_13 , 0 ) )     AS 유지고02_13
    ,      CASE WHEN SUM( ISNULL(CT.모집고02_13 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고02_13 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고02_13 , 0 ) ) ) * 100
           END                                      AS 유지고02_13_RAT

    ,      SUM( ISNULL(CT.모집고14_14 , 0 ) )     AS 모집고14_14
    ,      SUM( ISNULL(CT.유지고14_14 , 0 ) )     AS 유지고14_14
    ,      CASE WHEN SUM( ISNULL(CT.모집고14_14 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고14_14 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고14_14 , 0 ) ) ) * 100
           END                                      AS 유지고14_14_RAT

    ,      SUM( ISNULL(CT.모집고15_15 , 0 ) )     AS 모집고15_15
    ,      SUM( ISNULL(CT.유지고15_15 , 0 ) )     AS 유지고15_15
    ,      CASE WHEN SUM( ISNULL(CT.모집고15_15 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고15_15 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고15_15 , 0 ) ) ) * 100
           END                                      AS 유지고15_15_RAT

    ,      SUM( ISNULL(CT.모집고16_16 , 0 ) )     AS 모집고16_16
    ,      SUM( ISNULL(CT.유지고16_16 , 0 ) )     AS 유지고16_16
    ,      CASE WHEN SUM( ISNULL(CT.모집고16_16 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고16_16 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고16_16 , 0 ) ) ) * 100
           END                                      AS 유지고16_16_RAT

    ,      SUM( ISNULL(CT.모집고17_17 , 0 ) )     AS 모집고17_17
    ,      SUM( ISNULL(CT.유지고17_17 , 0 ) )     AS 유지고17_17
    ,      CASE WHEN SUM( ISNULL(CT.모집고17_17 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고17_17 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고17_17 , 0 ) ) ) * 100
           END                                      AS 유지고17_17_RAT

    ,      SUM( ISNULL(CT.모집고18_18 , 0 ) )     AS 모집고18_18
    ,      SUM( ISNULL(CT.유지고18_18 , 0 ) )     AS 유지고18_18
    ,      CASE WHEN SUM( ISNULL(CT.모집고18_18 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고18_18 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고18_18 , 0 ) ) ) * 100
           END                                      AS 유지고18_18_RAT

    ,      SUM( ISNULL(CT.모집고14_18 , 0 ) )     AS 모집고14_18
    ,      SUM( ISNULL(CT.유지고14_18 , 0 ) )     AS 유지고14_18
    ,      CASE WHEN SUM( ISNULL(CT.모집고14_18 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고14_18 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고14_18 , 0 ) ) ) * 100
           END                                      AS 유지고14_18_RAT

    ,      SUM( ISNULL(CT.모집고02_18 , 0 ) )     AS 모집고02_18
    ,      SUM( ISNULL(CT.유지고02_18 , 0 ) )     AS 유지고02_18
    ,      CASE WHEN SUM( ISNULL(CT.모집고02_18 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고02_18 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고02_18 , 0 ) ) ) * 100
           END                                      AS 유지고02_18_RAT

 
	FROM	#TEMP_기본자료 CT 
			LEFT OUTER JOIN #TEMP_기본자료2 CT2	ON  CT.사원코드  = CT2.NO_EMP AND CT2.YN_LEASEDISPLAY = 'T'
			LEFT OUTER JOIN 사원_상세1		HD	ON  CT.사원코드  = HD.사원코드 AND	ISNULL(HD.특별위촉여부,'F') = 'T'
	WHERE	CT.본부  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 본부 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'
	AND		CT.지사  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 지사 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'
	AND		CT.지점  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 지점 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'

	group by CT.본부, CT.본부명, CT.지사, CT.지사명, CT.지점, CT.지점명

	-- 합계로 만든 본부 순서값 셋팅
	UPDATE	A
	SET		A.순서 = B.순서3 
	FROM	#TEMP_최종결과 A, 점포마스터 B
	WHERE	A.지점 = B.점포코드 
	AND		A.팀 ='' AND A.레벨 = 3 AND A.순서 = 0


	/************************************************************************************************************************************************************************************
	  2. 팀계....레벨 = 4
	*************************************************************************************************************************************************************************************/			
	INSERT INTO #TEMP_최종결과
	SELECT	CT.본부			AS 본부	
	,		CT.본부명		AS 본부명	
	,		CT.지사			AS 지사	
	,		CT.지사명		AS 지사명	
	,		CT.지점			AS 지점	
	,		CT.지점명		AS 지점명	
	,		CT.팀			AS 팀		
	,		CT.팀명			AS 팀명	
	,		4				AS 레벨	
	,		0				AS 순서	
					 
	,		''				AS 사원코드
	,		''				AS 사원명	

	,		SUM( ISNULL(CT2.CURTOT_CNT  , 0 ) )      AS 업적내역_합산_건
    ,		SUM( ISNULL(CT2.CURTOT_MNAP , 0 ) )      AS 업적내역_합산_월납P

	--,		0				AS 업적내역_월평균_건	
	--,		0				AS 업적내역_월평균_월납P

	,      SUM( ISNULL(CT.모집고02_02 , 0 ) )     AS 모집고02_02
    ,      SUM( ISNULL(CT.유지고02_02 , 0 ) )     AS 유지고02_02
    ,      CASE WHEN SUM( ISNULL(CT.모집고02_02 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고02_02 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고02_02 , 0 ) ) ) * 100
           END                                      AS 유지고02_02_RAT

    ,      SUM( ISNULL(CT.모집고03_03 , 0 ) )     AS 모집고03_03
    ,      SUM( ISNULL(CT.유지고03_03 , 0 ) )     AS 유지고03_03
    ,      CASE WHEN SUM( ISNULL(CT.모집고03_03 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고03_03 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고03_03 , 0 ) ) ) * 100
           END                                      AS 유지고03_03_RAT

    ,      SUM( ISNULL(CT.모집고04_04 , 0 ) )     AS 모집고04_04
    ,      SUM( ISNULL(CT.유지고04_04 , 0 ) )     AS 유지고04_04
    ,      CASE WHEN SUM( ISNULL(CT.모집고04_04 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고04_04 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고04_04 , 0 ) ) ) * 100
           END                                      AS 유지고04_04_RAT

    ,      SUM( ISNULL(CT.모집고05_05 , 0 ) )     AS 모집고05_05
    ,      SUM( ISNULL(CT.유지고05_05 , 0 ) )     AS 유지고05_05
    ,      CASE WHEN SUM( ISNULL(CT.모집고05_05 , 0 ) ) = 0  --tams 유지고05_05로 표시되어있음..
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고05_05 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고05_05 , 0 ) ) ) * 100
           END                                      AS 유지고05_05_RAT

    ,      SUM( ISNULL(CT.모집고06_06, 0 ) )     AS 모집고06_06
    ,      SUM( ISNULL(CT.유지고06_06, 0 ) )     AS 유지고06_06
    ,      CASE WHEN SUM( ISNULL(CT.모집고06_06, 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고06_06, 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고06_06, 0 ) ) ) * 100
           END                                      AS 유지고06_06_RAT

    ,      SUM( ISNULL(CT.모집고02_06 , 0 ) )     AS 모집고02_06
    ,      SUM( ISNULL(CT.유지고02_06 , 0 ) )     AS 유지고02_06
    ,      CASE WHEN SUM( ISNULL(CT.모집고02_06 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고02_06 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고02_06 , 0 ) ) ) * 100
           END                                      AS 유지고02_06_RAT

    ,      SUM( ISNULL(CT.모집고07_07 , 0 ) )     AS 모집고07_07
    ,      SUM( ISNULL(CT.유지고07_07 , 0 ) )     AS 유지고07_07
    ,      CASE WHEN SUM( ISNULL(CT.모집고07_07 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고07_07 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고07_07 , 0 ) ) ) * 100
           END                                      AS 유지고07_07_RAT

    ,      SUM( ISNULL(CT.모집고08_08 , 0 ) )     AS 모집고08_08
    ,      SUM( ISNULL(CT.유지고08_08 , 0 ) )     AS 유지고08_08
    ,      CASE WHEN SUM( ISNULL(CT.모집고08_08 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고08_08 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고08_08 , 0 ) ) ) * 100
           END                                      AS 유지고08_08_RAT

    ,      SUM( ISNULL(CT.모집고09_09 , 0 ) )     AS 모집고09_09
    ,      SUM( ISNULL(CT.유지고09_09 , 0 ) )     AS 유지고09_09
    ,      CASE WHEN SUM( ISNULL(CT.모집고09_09 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고09_09 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고09_09 , 0 ) ) ) * 100
           END                                      AS 유지고09_09_RAT

    ,      SUM( ISNULL(CT.모집고10_10 , 0 ) )     AS 모집고10_10
    ,      SUM( ISNULL(CT.유지고10_10 , 0 ) )     AS 유지고10_10
    ,      CASE WHEN SUM( ISNULL(CT.모집고10_10 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고10_10 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고10_10 , 0 ) ) ) * 100
           END                                      AS 유지고10_10_RAT

    ,      SUM( ISNULL(CT.모집고11_11 , 0 ) )     AS 모집고11_11
    ,      SUM( ISNULL(CT.유지고11_11 , 0 ) )     AS 유지고11_11
    ,      CASE WHEN SUM( ISNULL(CT.모집고11_11 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고11_11 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고11_11 , 0 ) ) ) * 100
           END                                      AS 유지고11_11_RAT

    ,      SUM( ISNULL(CT.모집고12_12 , 0 ) )     AS 모집고12_12
    ,      SUM( ISNULL(CT.유지고12_12 , 0 ) )     AS 유지고12_12
    ,      CASE WHEN SUM( ISNULL(CT.모집고12_12 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고12_12 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고12_12 , 0 ) ) ) * 100
           END                                      AS 유지고12_12_RAT

    ,      SUM( ISNULL(CT.모집고13_13 , 0 ) )     AS 모집고13_13
    ,      SUM( ISNULL(CT.유지고13_13 , 0 ) )     AS 유지고13_13
    ,      CASE WHEN SUM( ISNULL(CT.모집고13_13 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고13_13 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고13_13 , 0 ) ) ) * 100
           END                                      AS 유지고13_13_RAT

    ,      SUM( ISNULL(CT.모집고07_13 , 0 ) )     AS 모집고07_13
    ,      SUM( ISNULL(CT.유지고07_13 , 0 ) )     AS 유지고07_13
    ,      CASE WHEN SUM( ISNULL(CT.모집고07_13 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고07_13 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고07_13 , 0 ) ) ) * 100
           END                                      AS 유지고07_13_RAT

    ,      SUM( ISNULL(CT.모집고02_13 , 0 ) )     AS 모집고02_13
    ,      SUM( ISNULL(CT.유지고02_13 , 0 ) )     AS 유지고02_13
    ,      CASE WHEN SUM( ISNULL(CT.모집고02_13 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고02_13 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고02_13 , 0 ) ) ) * 100
           END                                      AS 유지고02_13_RAT

    ,      SUM( ISNULL(CT.모집고14_14 , 0 ) )     AS 모집고14_14
    ,      SUM( ISNULL(CT.유지고14_14 , 0 ) )     AS 유지고14_14
    ,      CASE WHEN SUM( ISNULL(CT.모집고14_14 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고14_14 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고14_14 , 0 ) ) ) * 100
           END                                      AS 유지고14_14_RAT

    ,      SUM( ISNULL(CT.모집고15_15 , 0 ) )     AS 모집고15_15
    ,      SUM( ISNULL(CT.유지고15_15 , 0 ) )     AS 유지고15_15
    ,      CASE WHEN SUM( ISNULL(CT.모집고15_15 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고15_15 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고15_15 , 0 ) ) ) * 100
           END                                      AS 유지고15_15_RAT

    ,      SUM( ISNULL(CT.모집고16_16 , 0 ) )     AS 모집고16_16
    ,      SUM( ISNULL(CT.유지고16_16 , 0 ) )     AS 유지고16_16
    ,      CASE WHEN SUM( ISNULL(CT.모집고16_16 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고16_16 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고16_16 , 0 ) ) ) * 100
           END                                      AS 유지고16_16_RAT

    ,      SUM( ISNULL(CT.모집고17_17 , 0 ) )     AS 모집고17_17
    ,      SUM( ISNULL(CT.유지고17_17 , 0 ) )     AS 유지고17_17
    ,      CASE WHEN SUM( ISNULL(CT.모집고17_17 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고17_17 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고17_17 , 0 ) ) ) * 100
           END                                      AS 유지고17_17_RAT

    ,      SUM( ISNULL(CT.모집고18_18 , 0 ) )     AS 모집고18_18
    ,      SUM( ISNULL(CT.유지고18_18 , 0 ) )     AS 유지고18_18
    ,      CASE WHEN SUM( ISNULL(CT.모집고18_18 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고18_18 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고18_18 , 0 ) ) ) * 100
           END                                      AS 유지고18_18_RAT

    ,      SUM( ISNULL(CT.모집고14_18 , 0 ) )     AS 모집고14_18
    ,      SUM( ISNULL(CT.유지고14_18 , 0 ) )     AS 유지고14_18
    ,      CASE WHEN SUM( ISNULL(CT.모집고14_18 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고14_18 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고14_18 , 0 ) ) ) * 100
           END                                      AS 유지고14_18_RAT

    ,      SUM( ISNULL(CT.모집고02_18 , 0 ) )     AS 모집고02_18
    ,      SUM( ISNULL(CT.유지고02_18 , 0 ) )     AS 유지고02_18
    ,      CASE WHEN SUM( ISNULL(CT.모집고02_18 , 0 ) ) = 0
           THEN 0
           ELSE ( ( SUM( ISNULL(CT.유지고02_18 , 0 ) ) * 1.0 ) / SUM( ISNULL(CT.모집고02_18 , 0 ) ) ) * 100
           END                                      AS 유지고02_18_RAT

 
	FROM	#TEMP_기본자료 CT 
			LEFT OUTER JOIN #TEMP_기본자료2 CT2	ON  CT.사원코드  = CT2.NO_EMP AND CT2.YN_LEASEDISPLAY = 'T'
			LEFT OUTER JOIN 사원_상세1		HD	ON  CT.사원코드  = HD.사원코드 AND	ISNULL(HD.특별위촉여부,'F') = 'T'

	WHERE	CT.본부  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 본부 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'
	AND		CT.지사  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 지사 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'
	AND		CT.지점  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 지점 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'
	AND		CT.팀	  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 팀 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'

	group by CT.본부, CT.본부명, CT.지사, CT.지사명, CT.지점, CT.지점명, CT.팀, CT.팀명

	-- 합계로 만든 본부 순서값 셋팅
	UPDATE	A
	SET		A.순서 = B.순서3 
	FROM	#TEMP_최종결과 A, 점포마스터 B
	WHERE	A.팀 = B.점포코드 
	AND		A.레벨 = 4 AND A.순서 = 0
 
	/************************************************************************************************************************************************************************************
	  2. 팀....레벨 = 5
	*************************************************************************************************************************************************************************************/			
	INSERT INTO #TEMP_최종결과
	SELECT	CT.본부			AS 본부	
	,		CT.본부명		AS 본부명	
	,		CT.지사			AS 지사	
	,		CT.지사명		AS 지사명	
	,		CT.지점			AS 지점	
	,		CT.지점명		AS 지점명	
	,		CT.팀			AS 팀		
	,		CT.팀명			AS 팀명	
	,		5				AS 레벨	
	,		0				AS 순서	
					 
	,		CT.사원코드
	,		CT.사원명	

	,		ISNULL(CT2.CURTOT_CNT  , 0 )     AS 업적내역_합산_건
    ,		ISNULL(CT2.CURTOT_MNAP , 0 )     AS 업적내역_합산_월납P

	--,		0				AS 업적내역_월평균_건	
	--,		0				AS 업적내역_월평균_월납P

	,      ISNULL(CT.모집고02_02 , 0 )     AS 모집고02_02
    ,      ISNULL(CT.유지고02_02 , 0 )     AS 유지고02_02
    ,      CASE WHEN ISNULL(CT.모집고02_02 , 0 ) = 0
           THEN 0
           ELSE ( (  ISNULL(CT.유지고02_02 , 0 )  * 1.0 ) /  ISNULL(CT.모집고02_02 , 0 ) ) * 100
           END                                      AS 유지고02_02_RAT

    ,      ISNULL(CT.모집고03_03 , 0 )     AS 모집고03_03
    ,      ISNULL(CT.유지고03_03 , 0 )     AS 유지고03_03
    ,      CASE WHEN   ISNULL(CT.모집고03_03 , 0  ) = 0
           THEN 0
           ELSE ( (   ISNULL(CT.유지고03_03 , 0  ) * 1.0 ) /   ISNULL(CT.모집고03_03 , 0 )  ) * 100
           END                                      AS 유지고03_03_RAT

    ,      ISNULL(CT.모집고04_04 , 0 )     AS 모집고04_04
    ,      ISNULL(CT.유지고04_04 , 0 )     AS 유지고04_04
    ,      CASE WHEN  ISNULL(CT.모집고04_04 , 0 ) = 0
           THEN 0
           ELSE (  ( ISNULL(CT.유지고04_04 , 0 ) * 1.0 ) /  ISNULL(CT.모집고04_04 , 0 )  ) * 100
           END                                      AS 유지고04_04_RAT

    ,      ISNULL(CT.모집고05_05 , 0 )     AS 모집고05_05
    ,      ISNULL(CT.유지고05_05 , 0 )     AS 유지고05_05
    ,      CASE WHEN  ISNULL(CT.모집고05_05 , 0   ) = 0  --tams 유지고05_05로 표시되어있음..
           THEN 0
           ELSE ( (  ISNULL(CT.유지고05_05 , 0 )  * 1.0 ) /  ISNULL(CT.모집고05_05 , 0 )  ) * 100
           END                                      AS 유지고05_05_RAT

    ,      ISNULL(CT.모집고06_06, 0 )    AS 모집고06_06
    ,      ISNULL(CT.유지고06_06, 0 )    AS 유지고06_06
    ,      CASE WHEN   ISNULL(CT.모집고06_06, 0 )  = 0
           THEN 0
           ELSE ( (   ISNULL(CT.유지고06_06, 0 )  * 1.0 ) /  ISNULL(CT.모집고06_06, 0   ) ) * 100
           END                                      AS 유지고06_06_RAT

    ,      ISNULL(CT.모집고02_06 , 0 )     AS 모집고02_06
    ,      ISNULL(CT.유지고02_06 , 0 )     AS 유지고02_06
    ,      CASE WHEN ISNULL(CT.모집고02_06 , 0 ) = 0
           THEN 0
           ELSE ( ( ISNULL(CT.유지고02_06 , 0 ) * 1.0 ) /  ISNULL(CT.모집고02_06 , 0 )   ) * 100
           END                                      AS 유지고02_06_RAT

    ,       ISNULL(CT.모집고07_07 , 0 )      AS 모집고07_07
    ,       ISNULL(CT.유지고07_07 , 0 )      AS 유지고07_07
    ,      CASE WHEN  ISNULL(CT.모집고07_07 , 0 )  = 0
           THEN 0	 							  
           ELSE ( (  ISNULL(CT.유지고07_07 , 0 )  * 1.0 ) /  ISNULL(CT.모집고07_07 , 0 )  ) * 100
           END                                      AS 유지고07_07_RAT

    ,      ISNULL(CT.모집고08_08 , 0 )      AS 모집고08_08
    ,      ISNULL(CT.유지고08_08 , 0 )      AS 유지고08_08
    ,      CASE WHEN  ISNULL(CT.모집고08_08 , 0 )  = 0
           THEN 0	 
           ELSE ( (  ISNULL(CT.유지고08_08 , 0 ) * 1.0 ) /  ISNULL(CT.모집고08_08 , 0 )  ) * 100
           END                                      AS 유지고08_08_RAT

    ,      ISNULL(CT.모집고09_09 , 0 )     AS 모집고09_09
    ,      ISNULL(CT.유지고09_09 , 0 )     AS 유지고09_09
    ,      CASE WHEN  ISNULL(CT.모집고09_09 , 0 )  = 0
           THEN 0	 							  
           ELSE ( (  ISNULL(CT.유지고09_09 , 0 )  * 1.0 ) /   ISNULL(CT.모집고09_09 , 0 )  ) * 100
           END                                      AS 유지고09_09_RAT

    ,      ISNULL(CT.모집고10_10 , 0 )      AS 모집고10_10
    ,      ISNULL(CT.유지고10_10 , 0 )      AS 유지고10_10
    ,      CASE WHEN  ISNULL(CT.모집고10_10 , 0 )  = 0
           THEN 0	 							  
           ELSE ( (  ISNULL(CT.유지고10_10 , 0 )  * 1.0 ) /   ISNULL(CT.모집고10_10 , 0 )   ) * 100
           END                                      AS 유지고10_10_RAT

    ,      ISNULL(CT.모집고11_11 , 0 )     AS 모집고11_11
    ,      ISNULL(CT.유지고11_11 , 0 )     AS 유지고11_11
    ,      CASE WHEN  ISNULL(CT.모집고11_11 , 0 )  = 0
           THEN 0	 							  
           ELSE ( (  ISNULL(CT.유지고11_11 , 0 )  * 1.0 ) /  ISNULL(CT.모집고11_11 , 0 )  ) * 100
           END                                      AS 유지고11_11_RAT

    ,      ISNULL(CT.모집고12_12 , 0 )     AS 모집고12_12
    ,      ISNULL(CT.유지고12_12 , 0 )     AS 유지고12_12
    ,      CASE WHEN  ISNULL(CT.모집고12_12 , 0 )  = 0
           THEN 0	 							  
           ELSE ( (  ISNULL(CT.유지고12_12 , 0 )  * 1.0 ) /  ISNULL(CT.모집고12_12 , 0 )   ) * 100
           END                                      AS 유지고12_12_RAT

    ,      ISNULL(CT.모집고13_13 , 0 )      AS 모집고13_13
    ,      ISNULL(CT.유지고13_13 , 0 )      AS 유지고13_13
    ,      CASE WHEN  ISNULL(CT.모집고13_13 , 0 )  = 0
           THEN 0	 							  
           ELSE ( (  ISNULL(CT.유지고13_13 , 0 )  * 1.0 ) /  ISNULL(CT.모집고13_13 , 0 ) ) * 100
           END                                      AS 유지고13_13_RAT

    ,      ISNULL(CT.모집고07_13 , 0 )      AS 모집고07_13
    ,      ISNULL(CT.유지고07_13 , 0 )      AS 유지고07_13
    ,      CASE WHEN  ISNULL(CT.모집고07_13 , 0 )  = 0
           THEN 0	 							  
           ELSE ( (  ISNULL(CT.유지고07_13 , 0 )  * 1.0 ) /  ISNULL(CT.모집고07_13 , 0 ) )  * 100
           END                                      AS 유지고07_13_RAT

    ,      ISNULL(CT.모집고02_13 , 0 )      AS 모집고02_13
    ,      ISNULL(CT.유지고02_13 , 0 )      AS 유지고02_13
    ,      CASE WHEN  ISNULL(CT.모집고02_13 , 0 )  = 0
           THEN 0	 							  
           ELSE ( (  ISNULL(CT.유지고02_13 , 0 )  * 1.0 ) /  ISNULL(CT.모집고02_13 , 0 )  ) * 100
           END                                      AS 유지고02_13_RAT

    ,      ISNULL(CT.모집고14_14 , 0 )      AS 모집고14_14
    ,      ISNULL(CT.유지고14_14 , 0 )      AS 유지고14_14
    ,      CASE WHEN  ISNULL(CT.모집고14_14 , 0 )  = 0
           THEN 0	 							  
           ELSE ( (  ISNULL(CT.유지고14_14 , 0 )  * 1.0 ) /  ISNULL(CT.모집고14_14 , 0 )  ) * 100
           END                                      AS 유지고14_14_RAT

    ,      ISNULL(CT.모집고15_15 , 0 )      AS 모집고15_15
    ,      ISNULL(CT.유지고15_15 , 0 )      AS 유지고15_15
    ,      CASE WHEN ISNULL(CT.모집고15_15 , 0 )  = 0
           THEN 0								 
           ELSE ( ( ISNULL(CT.유지고15_15 , 0 )  * 1.0 ) / ISNULL(CT.모집고15_15 , 0 )  ) * 100
           END                                      AS 유지고15_15_RAT

    ,      ISNULL(CT.모집고16_16 , 0 )      AS 모집고16_16
    ,      ISNULL(CT.유지고16_16 , 0 )      AS 유지고16_16
    ,      CASE WHEN ISNULL(CT.모집고16_16 , 0 )  = 0
           THEN 0								 
           ELSE ( ( ISNULL(CT.유지고16_16 , 0 )  * 1.0 ) / ISNULL(CT.모집고16_16 , 0 )   ) * 100
           END                                      AS 유지고16_16_RAT

    ,      ISNULL(CT.모집고17_17 , 0 )      AS 모집고17_17
    ,      ISNULL(CT.유지고17_17 , 0 )      AS 유지고17_17
    ,      CASE WHEN ISNULL(CT.모집고17_17 , 0 )  = 0
           THEN 0								 
           ELSE ( ( ISNULL(CT.유지고17_17 , 0 )  * 1.0 ) / ISNULL(CT.모집고17_17 , 0 )  ) * 100
           END                                      AS 유지고17_17_RAT

    ,      ISNULL(CT.모집고18_18 , 0 )      AS 모집고18_18
    ,      ISNULL(CT.유지고18_18 , 0 )      AS 유지고18_18
    ,      CASE WHEN ISNULL(CT.모집고18_18 , 0 )  = 0
           THEN 0								 
           ELSE ( ( ISNULL(CT.유지고18_18 , 0 )  * 1.0 ) / ISNULL(CT.모집고18_18 , 0 ) ) * 100
           END                                      AS 유지고18_18_RAT

    ,      ISNULL(CT.모집고14_18 , 0 )      AS 모집고14_18
    ,      ISNULL(CT.유지고14_18 , 0 )      AS 유지고14_18
    ,      CASE WHEN ISNULL(CT.모집고14_18 , 0 )  = 0
           THEN 0								 
           ELSE ( ( ISNULL(CT.유지고14_18 , 0 )  * 1.0 ) / ISNULL(CT.모집고14_18 , 0 )  ) * 100
           END                                      AS 유지고14_18_RAT

    ,      ISNULL(CT.모집고02_18 , 0 )      AS 모집고02_18
    ,      ISNULL(CT.유지고02_18 , 0 )      AS 유지고02_18
    ,      CASE WHEN ISNULL(CT.모집고02_18 , 0 )  = 0
           THEN 0								 
           ELSE ( ( ISNULL(CT.유지고02_18 , 0 )  * 1.0 ) / ISNULL(CT.모집고02_18 , 0 )  ) * 100
           END                                      AS 유지고02_18_RAT

 
	FROM	#TEMP_기본자료 CT 
			LEFT OUTER JOIN #TEMP_기본자료2 CT2	ON  CT.사원코드  = CT2.NO_EMP 

	WHERE	CT.본부  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 본부 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'
	AND		CT.지사  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 지사 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'
	AND		CT.지점  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 지점 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'
	AND		CT.팀	  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 팀 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'

	-- 합계로 만든 본부 순서값 셋팅
	UPDATE	A
	SET		A.순서 = B.순서3 
	FROM	#TEMP_최종결과 A, 점포마스터 B
	WHERE	A.팀 = B.점포코드 
	AND		A.레벨 = 5 AND A.순서 = 0
 

	/************************************************************************************************************************************************************************************
	  6.최종결과
	*************************************************************************************************************************************************************************************/


	SELECT  (CASE WHEN A.레벨 = 5 THEN CONVERT(VARCHAR(MAX),(ROW_NUMBER() OVER(PARTITION BY 레벨 ORDER BY 순서))) ELSE '' END) AS [NO]
	,		A.본부					
	,		A.본부명					
	,		A.지사					
	,		A.지사명					
	,		A.지점					
	,		A.지점명					
	,		A.팀						
	,		A.팀명					
	,		A.레벨					
	,		A.순서					


	,		A.사원코드				
	,		A.사원명
	,		ISNULL(B.직책,'')	AS 직책			

	,		A.업적내역_합산_건		
	,		A.업적내역_합산_월납P		

	,		CEILING(FLOOR(A.업적내역_합산_건 * 1.0 ) / (CONVERT(INT,@MONTH_GAP) * 1.0)) AS 업적내역_월평균_건		
	,		CEILING(FLOOR(A.업적내역_합산_월납P * 1.0) / (CONVERT(INT,@MONTH_GAP) * 1.0)) AS 업적내역_월평균_월납P	

	,		A.모집고02_02 			
	,		A.유지고02_02 			
	,		A.비율02_02				

	,		A.모집고03_03 			
	,		A.유지고03_03 			
	,		A.비율03_03 				

	,		A.모집고04_04 			
	,		A.유지고04_04 			
	,		A.비율04_04 				
			
	,		A.모집고05_05 			
	,		A.유지고05_05				
	,		A.비율05_05 				

	,		A.모집고06_06 			
	,		A.유지고06_06 			
	,		A.비율06_06				

	,		A.모집고02_06 			
	,		A.유지고02_06 			
	,		A.비율02_06				

	,		A.모집고07_07 			
	,		A.유지고07_07 			
	,		A.비율07_07				

	,		A.모집고08_08 			
	,		A.유지고08_08 			
	,		A.비율08_08				

	,		A.모집고09_09 			
	,		A.유지고09_09 			
	,		A.비율09_09				

	,		A.모집고10_10 			
	,		A.유지고10_10 			
	,		A.비율10_10				

	,		A.모집고11_11 			
	,		A.유지고11_11 			
	,		A.비율11_11				

	,		A.모집고12_12 			
	,		A.유지고12_12 			
	,		A.비율12_12				

	,		A.모집고13_13 			
	,		A.유지고13_13 			
	,		A.비율13_13				

	,		A.모집고07_13 			
	,		A.유지고07_13 			
	,		A.비율07_13				

	,		A.모집고02_13 			
	,		A.유지고02_13 			
	,		A.비율02_13				

	,		A.모집고14_14 			
	,		A.유지고14_14 			
	,		A.비율14_14				

	,		A.모집고15_15 			
	,		A.유지고15_15 			
	,		A.비율15_15				

	,		A.모집고16_16 			
	,		A.유지고16_16 			
	,		A.비율16_16				

	,		A.모집고17_17 			
	,		A.유지고17_17 			
	,		A.비율17_17				

	,		A.모집고18_18 			
	,		A.유지고18_18 			
	,		A.비율18_18				

	,		A.모집고14_18 			
	,		A.유지고14_18 			
	,		A.비율14_18		 		

	,		A.모집고02_18 			
	,		A.유지고02_18 			
	,		A.비율02_18				

	FROM #TEMP_최종결과 A
		LEFT OUTER JOIN 사원마스터V B WITH(NOLOCK) ON A.사원코드 = B.사원코드 
	ORDER BY A.순서, A.레벨

END

