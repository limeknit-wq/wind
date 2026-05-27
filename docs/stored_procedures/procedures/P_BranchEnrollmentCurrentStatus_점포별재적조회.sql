
 -- select * FROM    DBO.[F_재적기준_사용인코드_전체기준]('20170615')      A

  -- P_BranchEnrollmentCurrentStatus_점포별재적조회 '0000000001','20190625'

CREATE PROC [dbo].[P_BranchEnrollmentCurrentStatus_점포별재적조회]
/*========================================================*/
-- 작성일   :   2016.06.17
-- 작성자   :   
-- 설명     :   점포별 재적현황 Ver2 - 조회 
/*========================================================*/
  @점포코드				AS	VARCHAR(10) 
 ,@ENTRUSTDT             AS VARCHAR(8)
AS

DECLARE @PM_ENTRUSTDT   AS  VARCHAR(8)
,       @PPM_ENTRUSTDT  AS  VARCHAR(8)
;

BEGIN

SET NOCOUNT ON;

		DECLARE @본부코드 VARCHAR(10)	=	''
		DECLARE @지사코드 VARCHAR(10)	=	''
		DECLARE @지점코드 VARCHAR(10)	=	''
		DECLARE @팀코드	  VARCHAR(10)	=	''
		DECLARE @점포레벨 VARCHAR(1)	=	''


		SELECT @점포레벨 = 점포레벨 FROM 점포마스터 WHERE 점포코드 = @점포코드

		IF @점포레벨 = '2'
			BEGIN
				SET @본부코드 = @점포코드
				SET @지사코드 = ''
				SET @지점코드 = ''
				SET @팀코드   = ''
			END
		/*ELSE IF @점포레벨 = '4'
			BEGIN
				SELECT @본부코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @점포코드
				SET @지사코드 = @점포코드
				SET @지점코드 = ''
				SET @팀코드   = ''
			END
			*/
		ELSE IF @점포레벨 = '5'
			BEGIN
				SELECT @지사코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @점포코드
				SELECT @본부코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @지사코드
				SET @지점코드 = @점포코드
				SET @팀코드   = ''
			END
		ELSE IF @점포레벨 = '6'
			BEGIN
				SELECT @지점코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @점포코드
				SELECT @지사코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @지점코드
				SELECT @본부코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @지사코드
				SET @팀코드 = @점포코드
			END

SET @PM_ENTRUSTDT = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(LEFT(@ENTRUSTDT,6) + '01' AS DATETIME)), 112);
SET @PPM_ENTRUSTDT = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(LEFT(CONVERT(NVARCHAR(8), DATEADD(mm, -1, CAST(LEFT(@ENTRUSTDT,6) + '01' AS DATETIME)), 112),6) + '01' AS DATETIME)), 112);


/*
SELECT	사원코드,  convert(int,((DATEDIFF (MM, CAST (MIN(A.협회등록일자) AS DATETIME), GETDATE ()))))   AS 위촉차월
    INTO	#TAMP_위촉차월
	FROM	사원_생손보협회등록말소이력 a(nolock)
	where isdate(A.협회등록일자) = 1 
	GROUP BY A.사원코드  


	CREATE NONCLUSTERED INDEX #TAMP_위촉차월 on #TAMP_위촉차월(사원코드);
*/		
	SELECT	HM.본부, HM.단축본부명, HM.지사, HM.지사명, HM.지점, HM.지점명, HM.팀, HM.팀명, HM.사원코드, HM.사원명
			
			, /*CASE WHEN ISNULL(HM.주민번호,'')='' THEN 0 ELSE datediff(yy,left(case(substring(HM.주민번호,7,1)) when '0' then '18'+HM.주민번호 
																when '9' then '18'+HM.주민번호 
																when '3' then '20'+HM.주민번호 
																when '4' then '20'+HM.주민번호 else '19'+HM.주민번호 end,8),convert(char(8),getdate(),112)) END as 나이
																*/
																'' 나이
														
			
		 
			, case when isdate(HM.입사일자)=1 then convert(int,((DATEDIFF (Y, CAST (HM.입사일자 AS DATETIME), GETDATE ())) /365)) else 0 end AS 입사년차 -- 2016.11.02 사원마스터 입사일자로 입사년차구하기...
			
			--, D.위촉차월 
	        -- ,  convert(int,((DATEDIFF (MM, CAST (HM.위촉일자 AS DATETIME), GETDATE ())))) 위촉차월
			,C.시점위촉차월 as 위촉차월
			, case when C.재적대상여부 = 'T' then 1 else 0 end AS 재적

			--, CASE WHEN HD.특별위촉여부 = 'T' THEN 1 ELSE 0 END AS 특별위촉


			, CM.순서3
	 INTO	#TAMP_사원집계 


	FROM	사원마스터V HM(nolock)
	        inner join F_재적기준('0000000001',left(@ENTRUSTDT,6)) C on HM.사원코드 = C.사원코드
			--LEFT OUTER JOIN 사원_상세1	HD(nolock) ON HM.사원코드 = HD.사원코드
			--LEFT OUTER JOIN F_재적기준_사용인코드_전체기준(convert(varchar(8),getDate(),112)) C ON HM.사원코드 = C.사원코드
			--LEFT OUTER JOIN #TAMP_위촉차월 D ON HM.사원코드 = D.사원코드 
			LEFT OUTER JOIN 점포마스터 CM(nolock) ON HM.직상점포코드 = CM.점포코드
			--LEFT OUTER JOIN #TAMP_입사년차 B ON HM.사원코드 = B.사원코드
			 
	
	WHERE C.재적대상여부 ='Y'


	CREATE NONCLUSTERED INDEX idx_사원집계 on #TAMP_사원집계(사원코드);

	;

WITH CTE_ENROLLMENT_A
(
    CD_DEPT
--,   CD_TEAM
,   NO_EMP
,   YN_LEASEDISPLAY

,	나이
,	입사년차
,	위촉차월

--,   DT_BIRTH
--,   NO_SOCIETY
,   DT_APPOINTED
,   YN_SPECIAL
,   YN_INFOUSEAGREE
,   YN_TOTCERTIFY
,	YN_L004
,	YN_L005
,	YN_L006
,	YN_L007
,	YN_L008
,	YN_L999
--인원
,   CUR_PERSON
,   PRE_PERSON
,   PPR_PERSON


-- 유자격자
,   YN_LIFECERTIFY
,   YN_FIRECERTIFY
,   YN_ALLCERTIFY
-- 유자격자 FP
,   YN_LIFECERTIFY_FP
,   YN_FIRECERTIFY_FP
,   YN_ALLCERTIFY_FP

-- 사용인 전체
,   CURTOT000_CNT
,   CURTOT100_CNT
,   CURTOT200_CNT
-- 사용인 FP
,   CURDUP000_CNT
,   CURDUP100_CNT
,   CURDUP200_CNT
--당월 코드 및 위촉일자
,   ISR101_CODE
,   ISR101_DATE
,   ISR102_CODE
,   ISR102_DATE
,   ISR103_CODE
,   ISR103_DATE
,   ISR104_CODE
,   ISR104_DATE
,   ISR105_CODE
,   ISR105_DATE
,   ISR106_CODE
,   ISR106_DATE
,   ISR107_CODE
,   ISR107_DATE
,   ISR108_CODE
,   ISR108_DATE
,   ISR109_CODE
,   ISR109_DATE
,   ISR110_CODE
,   ISR110_DATE
,   ISR111_CODE
,   ISR111_DATE
,   ISR112_CODE
,   ISR112_DATE
,   ISR113_CODE
,   ISR113_DATE
,   ISR114_CODE
,   ISR114_DATE
,   ISR115_CODE
,   ISR115_DATE
,   ISR116_CODE
,   ISR116_DATE
,   ISR117_CODE
,   ISR117_DATE
,   ISR118_CODE
,   ISR118_DATE
,   ISR119_CODE
,   ISR119_DATE

-- 2017.01.04 처브라이프 추가
,   ISR120_CODE
,   ISR120_DATE
-- 2017.09.24 푸르덴셜생명 추가
,   ISR121_CODE
,   ISR121_DATE
-- 2017.09.25 IBK연금 추가
,   ISR122_CODE
,   ISR122_DATE

,   ISR201_CODE
,   ISR201_DATE
,   ISR202_CODE
,   ISR202_DATE
,   ISR203_CODE
,   ISR203_DATE
,   ISR204_CODE
,   ISR204_DATE
,   ISR205_CODE
,   ISR205_DATE
,   ISR206_CODE
,   ISR206_DATE
,   ISR207_CODE
,   ISR207_DATE
,   ISR208_CODE
,   ISR208_DATE
,   ISR209_CODE
,   ISR209_DATE
,   ISR210_CODE
,   ISR210_DATE
,   ISR211_CODE  -- 더케이 손보
,   ISR211_DATE

,   ISR212_CODE
,   ISR212_DATE

)
 
AS
    (
    SELECT  J1.CD_DEPT                          AS CD_DEPT
   -- ,       J1.BR_TEAMCODE                      AS CD_TEAM
    ,       J1.NO_EMP                           AS NO_EMP
    ,       J1.YN_LEASEDISPLAY                  AS YN_LEASEDISPLAY
    --
	,		HM.나이
	,		convert(varchar,HM.입사년차)		AS 입사년차
	,		convert(varchar,HM.위촉차월)		AS 위촉차월


    --,       ISNULL(J1.DT_BIRTH, '')             AS DT_BIRTH
    --,       ISNULL(J1.NO_SOCIETY, '')           AS NO_SOCIETY
    ,       ISNULL(J1.DT_APPOINTED, '')         AS DT_APPOINTED

    ,       ISNULL(P1.특별위촉여부, 0)            AS YN_SPECIAL
    ,       ISNULL(P1.모경동여부, 0)       AS YN_INFOUSEAGREE

   -- ,       CASE WHEN ISNULL(P1.생보유자격여부, 0) > 0 THEN 1 ELSE 0 END        AS YN_LIFECERTIFY
  --  ,      CASE WHEN ISNULL(P1.손보유자격여부, 0) > 0 THEN 1 ELSE 0 END        AS YN_FIRECERTIFY
    --,       CASE WHEN ISNULL(P1.YN_LIFECERTIFY, 0) > 0 OR ISNULL(P1.YN_FIRECERTIFY, 0) > 0
    --        THEN 1
    --        ELSE 0
    --        END                                 AS YN_ALLCERTIFY
    --,       ISNULL(P1.전체유자격여부, 0)         AS YN_ALLCERTIFY
    ,       CASE WHEN ISNULL(P1.생보유자격여부, 0) > 0 OR ISNULL(P1.손보유자격여부, 0) > 0 OR ISNULL(P1.전체유자격여부, 0) > 0
            THEN 1
            ELSE 0
            END                                 AS YN_TOTCERTIFY

	,		ISNULL(P4.L004,0)					AS YN_L004
	,		ISNULL(P4.L005,0)					AS YN_L005
	,		ISNULL(P4.L006,0)					AS YN_L006
	,		ISNULL(P4.L007,0)					AS YN_L007
	,		ISNULL(P4.L008,0)					AS YN_L008
	,		ISNULL(P4.L999,0)					AS YN_L999
    --인원
    ,       ISNULL(P1.재적수, 0)            AS CUR_PERSON
    ,       ISNULL(P2.재적수, 0)            AS PRE_PERSON
    ,       ISNULL(P3.재적수, 0)            AS PPR_PERSON

	
	-- 유자격전체YN_LIFECERTIFY
	,       P1.생보유자격여부  AS  YN_LIFECERTIFY  -- 생보유자격 
    ,       P1.손보유자격여부  as  YN_FIRECERTIFY  -- 손보유자격
    ,       CASE WHEN ISNULL(P1.생보유자격여부, 0) > 0 AND ISNULL(P1.손보유자격여부, 0) > 0 THEN 1 ELSE 0 END   AS  YN_ALLCERTIFY  -- 생손보 모두.

    -- 유자격 FP
	,        P1.생보유자격여부_FP  AS  YN_LIFECERTIFY_FP  -- 생보유자격 
    ,        P1.손보유자격여부_FP  AS  YN_FIRECERTIFY_FP  -- 손보유자격
    ,       CASE WHEN ISNULL(P1.생보유자격여부_FP, 0) > 0 AND ISNULL(P1.손보유자격여부_FP, 0) > 0 THEN 1 ELSE 0 END   AS  YN_ALLCERTIFY_FP  -- 생손보 모두.

  --  사용인 전체
	,        P1.생보사용인여부 AS  CURTOT100_CNT  -- 생보  
    ,        P1.손보사용인여부 AS  CURTOT200_CNT  -- 손보 
    ,       CASE WHEN ISNULL(P1.생보사용인여부, 0) > 0 AND ISNULL(P1.손보사용인여부, 0) > 0 THEN 1 ELSE 0 END   AS  CURTOT000_CNT  -- 생손보 모두.

    -- 사용인 FP
	,        P1.생보사용인여부_FP  AS  CURDUP100_CNT  -- 생보유자격 
    ,        P1.손보사용인여부_FP  AS  CURDUP200_CNT  -- 손보유자격
    ,       CASE WHEN ISNULL(P1.생보사용인여부_FP, 0) > 0 AND ISNULL(P1.손보사용인여부_FP, 0) > 0 THEN 1 ELSE 0 END   AS  CURDUP000_CNT  -- 생손보 모두.

	/*
    -- 사용인 전체
    ,       CURTOT000_CNT   =   ISNULL(
                                P1.ISR101_CNT + P1.ISR102_CNT + P1.ISR103_CNT + P1.ISR104_CNT + P1.ISR105_CNT
                            +   P1.ISR106_CNT + P1.ISR107_CNT + P1.ISR108_CNT + P1.ISR109_CNT + P1.ISR110_CNT
                            +   P1.ISR111_CNT + P1.ISR112_CNT + P1.ISR113_CNT + P1.ISR114_CNT + P1.ISR115_CNT
                            +   P1.ISR116_CNT + P1.ISR117_CNT + P1.ISR118_CNT + P1.ISR119_CNT + P1.ISR120_CNT
							+   P1.ISR121_CNT + P1.ISR122_CNT 
                            +   P1.ISR201_CNT + P1.ISR202_CNT + P1.ISR203_CNT + P1.ISR204_CNT + P1.ISR205_CNT
                            +   P1.ISR206_CNT + P1.ISR207_CNT + P1.ISR208_CNT + P1.ISR209_CNT + P1.ISR210_CNT
                            +   P1.ISR211_CNT +   P1.ISR212_CNT
                            , 0)
    ,       CURTOT100_CNT   =   ISNULL(
                                P1.ISR101_CNT + P1.ISR102_CNT + P1.ISR103_CNT + P1.ISR104_CNT + P1.ISR105_CNT
                            +   P1.ISR106_CNT + P1.ISR107_CNT + P1.ISR108_CNT + P1.ISR109_CNT + P1.ISR110_CNT
                            +   P1.ISR111_CNT + P1.ISR112_CNT + P1.ISR113_CNT + P1.ISR114_CNT + P1.ISR115_CNT
                            +   P1.ISR116_CNT + P1.ISR117_CNT + P1.ISR118_CNT + P1.ISR119_CNT + P1.ISR120_CNT+ P1.ISR121_CNT+ P1.ISR122_CNT
                            , 0)
    ,       CURTOT200_CNT   =   ISNULL(
                            +   P1.ISR201_CNT + P1.ISR202_CNT + P1.ISR203_CNT + P1.ISR204_CNT + P1.ISR205_CNT
                            +   P1.ISR206_CNT + P1.ISR207_CNT + P1.ISR208_CNT + P1.ISR209_CNT + P1.ISR210_CNT
                            +   P1.ISR211_CNT +   P1.ISR212_CNT  
                            , 0)
    -- 사용인 FP 
    ,       CURDUP000_CNT   =   CASE WHEN   ISNULL(
                                                P1.ISR101_CNT + P1.ISR102_CNT + P1.ISR103_CNT + P1.ISR104_CNT + P1.ISR105_CNT
                                            +   P1.ISR106_CNT + P1.ISR107_CNT + P1.ISR108_CNT + P1.ISR109_CNT + P1.ISR110_CNT
                                            +   P1.ISR111_CNT + P1.ISR112_CNT + P1.ISR113_CNT + P1.ISR114_CNT + P1.ISR115_CNT
                                            +   P1.ISR116_CNT + P1.ISR117_CNT + P1.ISR118_CNT + P1.ISR119_CNT + P1.ISR120_CNT+ P1.ISR121_CNT+ P1.ISR122_CNT
                                            , 0) > 0
                                    AND     ISNULL(
                                            +   P1.ISR201_CNT + P1.ISR202_CNT + P1.ISR203_CNT + P1.ISR204_CNT + P1.ISR205_CNT
                                            +   P1.ISR206_CNT + P1.ISR207_CNT + P1.ISR208_CNT + P1.ISR209_CNT + P1.ISR210_CNT
                                            +   P1.ISR211_CNT +   P1.ISR212_CNT
                                            , 0) > 0
                                THEN 1 ELSE 0 END
    ,       CURDUP100_CNT   =   CASE WHEN   ISNULL(
                                                P1.ISR101_CNT + P1.ISR102_CNT + P1.ISR103_CNT + P1.ISR104_CNT + P1.ISR105_CNT
                                            +   P1.ISR106_CNT + P1.ISR107_CNT + P1.ISR108_CNT + P1.ISR109_CNT + P1.ISR110_CNT
                                            +   P1.ISR111_CNT + P1.ISR112_CNT + P1.ISR113_CNT + P1.ISR114_CNT + P1.ISR115_CNT
                                            +   P1.ISR116_CNT + P1.ISR117_CNT + P1.ISR118_CNT + P1.ISR119_CNT + P1.ISR120_CNT+ P1.ISR121_CNT+ P1.ISR122_CNT
                                            , 0) > 0
                                    AND     ISNULL(
                                            +   P1.ISR201_CNT + P1.ISR202_CNT + P1.ISR203_CNT + P1.ISR204_CNT + P1.ISR205_CNT
                                            +   P1.ISR206_CNT + P1.ISR207_CNT + P1.ISR208_CNT + P1.ISR209_CNT + P1.ISR210_CNT
                                            +   P1.ISR211_CNT +   P1.ISR212_CNT
                                            , 0) = 0
                                THEN 1 ELSE 0 END
    ,       CURDUP200_CNT   =   CASE WHEN   ISNULL(
                                                P1.ISR101_CNT + P1.ISR102_CNT + P1.ISR103_CNT + P1.ISR104_CNT + P1.ISR105_CNT
                                            +   P1.ISR106_CNT + P1.ISR107_CNT + P1.ISR108_CNT + P1.ISR109_CNT + P1.ISR110_CNT
                                            +   P1.ISR111_CNT + P1.ISR112_CNT + P1.ISR113_CNT + P1.ISR114_CNT + P1.ISR115_CNT
                                            +   P1.ISR116_CNT + P1.ISR117_CNT + P1.ISR118_CNT + P1.ISR119_CNT + P1.ISR120_CNT+ P1.ISR121_CNT+ P1.ISR122_CNT
                                            , 0) = 0
                                    AND     ISNULL(
                                            +   P1.ISR201_CNT + P1.ISR202_CNT + P1.ISR203_CNT + P1.ISR204_CNT + P1.ISR205_CNT
                                            +   P1.ISR206_CNT + P1.ISR207_CNT + P1.ISR208_CNT + P1.ISR209_CNT + P1.ISR210_CNT
                                            +   P1.ISR211_CNT +   P1.ISR212_CNT
                                            , 0) > 0
                                THEN 1 ELSE 0 END
  */
    --당월 인원 및 코드
    ,       ISNULL(P1.ISR101_CODE, '')  AS ISR101_CODE
    ,       ISNULL(P1.ISR101_DATE, '')  AS ISR101_DATE
    ,       ISNULL(P1.ISR102_CODE, '')  AS ISR102_CODE
    ,       ISNULL(P1.ISR102_DATE, '')  AS ISR102_DATE
    ,       ISNULL(P1.ISR103_CODE, '')  AS ISR103_CODE
    ,       ISNULL(P1.ISR103_DATE, '')  AS ISR103_DATE
    ,       ISNULL(P1.ISR104_CODE, '')  AS ISR104_CODE
    ,       ISNULL(P1.ISR104_DATE, '')  AS ISR104_DATE
    ,       ISNULL(P1.ISR105_CODE, '')  AS ISR105_CODE
    ,       ISNULL(P1.ISR105_DATE, '')  AS ISR105_DATE
    ,       ISNULL(P1.ISR106_CODE, '')  AS ISR106_CODE
    ,       ISNULL(P1.ISR106_DATE, '')  AS ISR106_DATE
    ,       ISNULL(P1.ISR107_CODE, '')  AS ISR107_CODE
    ,       ISNULL(P1.ISR107_DATE, '')  AS ISR107_DATE
    ,       ISNULL(P1.ISR108_CODE, '')  AS ISR108_CODE
    ,       ISNULL(P1.ISR108_DATE, '')  AS ISR108_DATE
    ,       ISNULL(P1.ISR109_CODE, '')  AS ISR109_CODE
    ,       ISNULL(P1.ISR109_DATE, '')  AS ISR109_DATE
    ,       ISNULL(P1.ISR110_CODE, '')  AS ISR110_CODE
    ,       ISNULL(P1.ISR110_DATE, '')  AS ISR110_DATE
    ,       ISNULL(P1.ISR111_CODE, '')  AS ISR111_CODE
    ,       ISNULL(P1.ISR111_DATE, '')  AS ISR111_DATE
    ,       ISNULL(P1.ISR112_CODE, '')  AS ISR112_CODE
    ,       ISNULL(P1.ISR112_DATE, '')  AS ISR112_DATE
    ,       ISNULL(P1.ISR113_CODE, '')  AS ISR113_CODE
    ,       ISNULL(P1.ISR113_DATE, '')  AS ISR113_DATE
    ,       ISNULL(P1.ISR114_CODE, '')  AS ISR114_CODE
    ,       ISNULL(P1.ISR114_DATE, '')  AS ISR114_DATE
    ,       ISNULL(P1.ISR115_CODE, '')  AS ISR115_CODE
    ,       ISNULL(P1.ISR115_DATE, '')  AS ISR115_DATE
    ,       ISNULL(P1.ISR116_CODE, '')  AS ISR116_CODE
    ,       ISNULL(P1.ISR116_DATE, '')  AS ISR116_DATE
    ,       ISNULL(P1.ISR117_CODE, '')  AS ISR117_CODE
    ,       ISNULL(P1.ISR117_DATE, '')  AS ISR117_DATE
    ,       ISNULL(P1.ISR118_CODE, '')  AS ISR118_CODE
    ,       ISNULL(P1.ISR118_DATE, '')  AS ISR118_DATE
    ,       ISNULL(P1.ISR119_CODE, '')  AS ISR119_CODE
    ,       ISNULL(P1.ISR119_DATE, '')  AS ISR119_DATE

	-- 2017.01.04 처브라이프 추가
	,       ISNULL(P1.ISR120_CODE, '')  AS ISR120_CODE
    ,       ISNULL(P1.ISR120_DATE, '')  AS ISR120_DATE
	-- 2017.09.24 푸르덴셜 추가
	,       ISNULL(P1.ISR121_CODE, '')  AS ISR121_CODE
    ,       ISNULL(P1.ISR121_DATE, '')  AS ISR121_DATE
	-- 2017.01.04 처브라이프 추가
	,       ISNULL(P1.ISR122_CODE, '')  AS ISR122_CODE
    ,       ISNULL(P1.ISR122_DATE, '')  AS ISR122_DATE

    ,       ISNULL(P1.ISR201_CODE, '')  AS ISR201_CODE
    ,       ISNULL(P1.ISR201_DATE, '')  AS ISR201_DATE
    ,       ISNULL(P1.ISR202_CODE, '')  AS ISR202_CODE
    ,       ISNULL(P1.ISR202_DATE, '')  AS ISR202_DATE
    ,       ISNULL(P1.ISR203_CODE, '')  AS ISR203_CODE
    ,       ISNULL(P1.ISR203_DATE, '')  AS ISR203_DATE
    ,       ISNULL(P1.ISR204_CODE, '')  AS ISR204_CODE
    ,       ISNULL(P1.ISR204_DATE, '')  AS ISR204_DATE
    ,       ISNULL(P1.ISR205_CODE, '')  AS ISR205_CODE
    ,       ISNULL(P1.ISR205_DATE, '')  AS ISR205_DATE
    ,       ISNULL(P1.ISR206_CODE, '')  AS ISR206_CODE
    ,       ISNULL(P1.ISR206_DATE, '')  AS ISR206_DATE
    ,       ISNULL(P1.ISR207_CODE, '')  AS ISR207_CODE
    ,       ISNULL(P1.ISR207_DATE, '')  AS ISR207_DATE
    ,       ISNULL(P1.ISR208_CODE, '')  AS ISR208_CODE
    ,       ISNULL(P1.ISR208_DATE, '')  AS ISR208_DATE
    ,       ISNULL(P1.ISR209_CODE, '')  AS ISR209_CODE
    ,       ISNULL(P1.ISR209_DATE, '')  AS ISR209_DATE
    ,       ISNULL(P1.ISR210_CODE, '')  AS ISR210_CODE
    ,       ISNULL(P1.ISR210_DATE, '')  AS ISR210_DATE
    ,       ISNULL(P1.ISR211_CODE, '')  AS ISR211_CODE
    ,       ISNULL(P1.ISR211_DATE, '')  AS ISR211_DATE

	,       ISNULL(P1.ISR212_CODE, '')  AS ISR212_CODE
    ,       ISNULL(P1.ISR212_DATE, '')  AS ISR212_DATE

    FROM    (   
            SELECT  A.사원코드 AS NO_EMP, A.직상점포코드 AS CD_DEPT, 'Y' AS YN_LEASEDISPLAY, A.위촉일자 AS DT_APPOINTED 
            FROM  dbo.F_재적기준('0000000001',left(@ENTRUSTDT,6)) A --  DBO.[F_재적기준_사용인코드_전체기준](@ENTRUSTDT)      A
			--WHERE	ISNULL(A.BR_TEAMCODE,'') <> ''
            UNION
            SELECT  A.사원코드 AS NO_EMP, A.직상점포코드 AS CD_DEPT, 'Y' AS YN_LEASEDISPLAY, A.위촉일자 AS DT_APPOINTED 
            FROM  dbo.F_재적기준('0000000001',left(@PM_ENTRUSTDT,6)) A --  DBO.[F_재적기준_사용인코드_전체기준](@PM_ENTRUSTDT)   A
			--WHERE	ISNULL(A.BR_TEAMCODE,'') <> ''
            UNION
            SELECT  A.사원코드 AS NO_EMP, A.직상점포코드 AS CD_DEPT, 'Y' AS YN_LEASEDISPLAY, A.위촉일자 AS DT_APPOINTED 
            FROM   dbo.F_재적기준('0000000001',left(@PPM_ENTRUSTDT,6)) A  -- DBO.[F_재적기준_사용인코드_전체기준](@PPM_ENTRUSTDT)  A
			--WHERE	ISNULL(A.BR_TEAMCODE,'') <> ''
            )                                                                           J1
            --당월 원수사 등록 FP코드로 재적인 검색
            LEFT OUTER JOIN DBO.[F_재적기준_사용인코드_전체기준](@ENTRUSTDT)      P1
                ON  J1.NO_EMP = P1.사원코드 AND J1.CD_DEPT = P1.점포코드 --AND J1.BR_TEAMCODE = P1.BR_TEAMCODE
            --전월 재적인(최소 한개의 미해촉된 FP코드 등록된 사원)
            LEFT OUTER JOIN DBO.[F_재적기준_사용인코드_전체기준](@PM_ENTRUSTDT)   P2
                ON  J1.NO_EMP = P2.사원코드 AND J1.CD_DEPT = P2.점포코드 --AND J1.BR_TEAMCODE = P2.BR_TEAMCODE
            --전전월 재적인(최소 한개의 미해촉된 FP코드 등록된 사원)
            LEFT OUTER JOIN  DBO.[F_재적기준_사용인코드_전체기준](@PPM_ENTRUSTDT) P3
                ON  J1.NO_EMP = P3.사원코드 AND J1.CD_DEPT = P3.점포코드-- AND J1.BR_TEAMCODE = P3.BR_TEAMCODE
			LEFT OUTER JOIN  DBO.[F_사원_자격증]() P4
				ON  J1.NO_EMP = P4.NO_EMP AND J1.CD_DEPT = P4.CD_DEPT --AND J1.BR_TEAMCODE = P4.BR_TEAMCODE
			LEFT OUTER JOIN #TAMP_사원집계 HM ON J1.NO_EMP = HM.사원코드
    )

, CTE_ENROLLMENT_B 
(
    ENTRUSTDT
,   YN_DISPLAY

,   NM_REGION
,   CD_REGION
,   NM_DIVISION
,   CD_DIVISION
,   NM_BRANCH
,   CD_BRANCH
,   NM_TEAM
,   CD_TEAM
,   NM_KORNAME
,   NO_EMP
,   CD_JOBRES
,   NM_JOBRES

,	나이
,	입사년차
,	위촉차월


,   NO_SORT1
--,   NO_SORT2
 ,   ROW_LEVEL
--,   ROW_NUM

--,   DT_BIRTH
--,   NO_SOCIETY
,   DT_APPOINTED
,   YN_SPECIAL
,   YN_INFOUSEAGREE
--재적기준 유자격자

,   YN_TOTCERTIFY
--자격증
,	YN_L004
,	YN_L005
,	YN_L006
,	YN_L007
,	YN_L008
,	YN_L999
--인원
,   CUR_PERSON
,   PRE_PERSON
,   PPR_PERSON
-- 유자격 전체
,   YN_LIFECERTIFY
,   YN_FIRECERTIFY
,   YN_ALLCERTIFY
-- 유자격 fp
,   YN_LIFECERTIFY_FP
,   YN_FIRECERTIFY_FP
,   YN_ALLCERTIFY_FP
--원수사 보유코드 수
,   CURTOT000_CNT
,   CURTOT100_CNT
,   CURTOT200_CNT
--생손보모두보유/생보만/손보만
,   CURDUP000_CNT
,   CURDUP100_CNT
,   CURDUP200_CNT
--당월 코드 및 위촉일자
,   ISR101_CODE
,   ISR101_DATE
,   ISR102_CODE
,   ISR102_DATE
,   ISR103_CODE
,   ISR103_DATE
,   ISR104_CODE
,   ISR104_DATE
,   ISR105_CODE
,   ISR105_DATE
,   ISR106_CODE
,   ISR106_DATE
,   ISR107_CODE
,   ISR107_DATE
,   ISR108_CODE
,   ISR108_DATE
,   ISR109_CODE
,   ISR109_DATE
,   ISR110_CODE
,   ISR110_DATE
,   ISR111_CODE
,   ISR111_DATE
,   ISR112_CODE
,   ISR112_DATE
,   ISR113_CODE
,   ISR113_DATE
,   ISR114_CODE
,   ISR114_DATE
,   ISR115_CODE
,   ISR115_DATE
,   ISR116_CODE
,   ISR116_DATE
,   ISR117_CODE
,   ISR117_DATE
,   ISR118_CODE
,   ISR118_DATE
,   ISR119_CODE
,   ISR119_DATE

,   ISR120_CODE
,   ISR120_DATE
,   ISR121_CODE
,   ISR121_DATE
,   ISR122_CODE
,   ISR122_DATE

,   ISR201_CODE
,   ISR201_DATE
,   ISR202_CODE
,   ISR202_DATE
,   ISR203_CODE
,   ISR203_DATE
,   ISR204_CODE
,   ISR204_DATE
,   ISR205_CODE
,   ISR205_DATE
,   ISR206_CODE
,   ISR206_DATE
,   ISR207_CODE
,   ISR207_DATE
,   ISR208_CODE
,   ISR208_DATE
,   ISR209_CODE
,   ISR209_DATE
,   ISR210_CODE
,   ISR210_DATE
,   ISR211_CODE
,   ISR211_DATE

,   ISR212_CODE
,   ISR212_DATE
)
AS
    (
    /*------------------------------------------------------------------------------------------------*/
    --본부별 / 지사별 / 지점별 / 팀별 / FP별 조회
    -- 5 : 전체계
    -- 4 : 본부별
    -- 3 : 지사별
    -- 2 : 지점별
    -- 1 : 팀별
    -- 0 : FP별
    /*------------------------------------------------------------------------------------------------*/
    SELECT  ENTRUSTDT       =   @ENTRUSTDT

    ,       YN_DISPLAY      =   MAX(CT.YN_LEASEDISPLAY)

    ,       NM_REGION       =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN CASE WHEN MAX(BR.본부명) = '본사' THEN '본사' ELSE MAX(BR.단축본부명) END -- ''
                                WHEN 1 THEN CASE WHEN MAX(BR.본부명) = '본사' THEN '본사' ELSE MAX(BR.단축본부명) END -- ''
                                WHEN 2 THEN CASE WHEN MAX(BR.본부명) = '본사' THEN '본사' ELSE MAX(BR.단축본부명) END -- ''
                                WHEN 3 THEN CASE WHEN MAX(BR.본부명) = '본사' THEN '본사' ELSE MAX(BR.단축본부명) END -- ''
                                WHEN 4 THEN CASE WHEN MAX(BR.본부명) = '본사' THEN '본사' ELSE MAX(BR.단축본부명) END	
                                WHEN 5 THEN '회사계'
                                END
    ,       CD_REGION       =   BR.본부
    ,       NM_DIVISION     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MAX(BR.지사명) --''
                                WHEN 1 THEN MAX(BR.지사명) --''
                                WHEN 2 THEN MAX(BR.지사명) --''
                                WHEN 3 THEN MAX(BR.지사명)
                                WHEN 4 THEN ''
                                WHEN 5 THEN ''
                                END
    ,       CD_DIVISION     =   BR.지사
    ,       NM_BRANCH       =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MAX(BR.지점명) --''
                                WHEN 1 THEN MAX(BR.지점명) --''
                                WHEN 2 THEN MAX(BR.지점명)
                                WHEN 3 THEN ''
                                WHEN 4 THEN ''
                                WHEN 5 THEN ''
                                END
    ,       CD_BRANCH       =   BR.지점
    ,       NM_TEAM         =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MAX(BR.팀명) --''
                                WHEN 1 THEN MAX(BR.팀명)
                                WHEN 2 THEN ''
                                WHEN 3 THEN ''
                                WHEN 4 THEN ''
                                WHEN 5 THEN ''
                                END
    ,       CD_TEAM         =   BR.팀
    ,       NM_KORNAME      =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MAX(HU.사원명)
                                WHEN 1 THEN ''
                                WHEN 2 THEN ''
                                WHEN 3 THEN ''
                                WHEN 4 THEN ''
                                WHEN 5 THEN ''
                                END
    ,       NO_EMP          =   HU.사원코드
    ,       CD_JOBRES       =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MIN(HU.직책코드)
                                WHEN 1 THEN ''
                                WHEN 2 THEN ''
                                WHEN 3 THEN ''
                                WHEN 4 THEN ''
                                WHEN 5 THEN ''
                                END
    ,       NM_JOBRES       =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MIN(S1.NM_CODE)
                                WHEN 1 THEN ''
                                WHEN 2 THEN ''
                                WHEN 3 THEN ''
                                WHEN 4 THEN ''
                                WHEN 5 THEN ''
                                END

	 ,       나이       =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN CASE WHEN LEFT(MIN(CT.나이),1) = '1' THEN '10대'
			 									 WHEN	LEFT(MIN(CT.나이),1) = '2' THEN '20대'
												 WHEN	LEFT(MIN(CT.나이),1) = '3' THEN '30대'
												 WHEN	LEFT(MIN(CT.나이),1) = '4' THEN '40대'
												 WHEN	LEFT(MIN(CT.나이),1) = '5' THEN '50대'
												 WHEN	LEFT(MIN(CT.나이),1) = '6' THEN '60대'	
												 WHEN	LEFT(MIN(CT.나이),1) = '7' THEN '70대'
												 WHEN	LEFT(MIN(CT.나이),1) = '0' THEN 'X'
												 ELSE '80대이상' END
                                WHEN 1 THEN ''
                                WHEN 2 THEN ''
                                WHEN 3 THEN ''
                                WHEN 4 THEN ''
                                WHEN 5 THEN ''
                                END
	 ,       입사년차       =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MIN(CT.입사년차)
                                WHEN 1 THEN ''
                                WHEN 2 THEN ''
                                WHEN 3 THEN ''
                                WHEN 4 THEN ''
                                WHEN 5 THEN ''
                                END

	 ,       위촉차월       =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MIN(CT.위촉차월)
                                WHEN 1 THEN ''
                                WHEN 2 THEN ''
                                WHEN 3 THEN ''
                                WHEN 4 THEN ''
                                WHEN 5 THEN ''
                                END

    ,       NO_SORT1        =   MIN(BR.순서3)		--CASE WHEN BR.본부 = '0000000010' THEN 999999 ELSE MIN(BR.순서3) END		--select * from 점포마스터 where 과거조직코드 = 'A000101'
   --,       NO_SORT2        =   MIN(BR.순서2)
    ,       ROW_LEVEL       =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN '6'
                                WHEN 1 THEN '5'
                                WHEN 2 THEN '4'
                                WHEN 3 THEN '3'
                                WHEN 4 THEN '2'
                                WHEN 5 THEN '1'
                                END
  /*  ,       ROW_NUM         =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN ''
                                WHEN 1 THEN ''
                                WHEN 2 THEN ''
                                WHEN 3 THEN MIN(SS.ROW_NUM)
                                WHEN 4 THEN ''
                                WHEN 5 THEN ''
                                END
								*/

   /* ,       DT_BIRTH        =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN ''
                                WHEN 1 THEN ''
                                WHEN 2 THEN REPLACE(
                                            SUBSTRING(MAX(CT.DT_BIRTH), 1, 4)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.DT_BIRTH), 5, 2)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.DT_BIRTH), 7, 2)
                                            , '--', '')
                                WHEN 3 THEN ''
                                WHEN 4 THEN ''
                                WHEN 5 THEN ''
                                END

    ,       NO_SOCIETY      =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN ''
                                WHEN 1 THEN ''
                                WHEN 2 THEN MAX(CT.NO_SOCIETY)
                                WHEN 3 THEN ''
                                WHEN 4 THEN ''
                                WHEN 5 THEN ''
                                END
	*/
    ,       DT_APPOINTED    =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN REPLACE(
                                            SUBSTRING(MAX(CT.DT_APPOINTED), 1, 4)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.DT_APPOINTED), 5, 2)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.DT_APPOINTED), 7, 2)
                                            , '--', '')
                                WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.DT_APPOINTED, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.DT_APPOINTED, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.DT_APPOINTED, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.DT_APPOINTED, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.DT_APPOINTED, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                END
    ,       YN_SPECIAL      =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN CASE WHEN SUM(CT.YN_SPECIAL) > 0 THEN 'O' ELSE '' END
                                WHEN 1 THEN CAST(SUM(CT.YN_SPECIAL) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CT.YN_SPECIAL) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CT.YN_SPECIAL) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CT.YN_SPECIAL) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CT.YN_SPECIAL) AS NVARCHAR(10))
                                END
    ,       YN_INFOUSEAGREE =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN CASE WHEN SUM(CT.YN_INFOUSEAGREE) > 0 THEN 'O' ELSE '' END
                                WHEN 1 THEN CAST(SUM(CT.YN_INFOUSEAGREE) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CT.YN_INFOUSEAGREE) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CT.YN_INFOUSEAGREE) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CT.YN_INFOUSEAGREE) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CT.YN_INFOUSEAGREE) AS NVARCHAR(10))
                                END

   
    ,       YN_TOTCERTIFY   =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                --WHEN 0 THEN CASE WHEN SUM(CT.YN_TOTCERTIFY) > 0 THEN 'O' ELSE '' END
                                WHEN 0 THEN ''
                                WHEN 1 THEN CAST(SUM(CT.YN_TOTCERTIFY) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CT.YN_TOTCERTIFY) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CT.YN_TOTCERTIFY) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CT.YN_TOTCERTIFY) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CT.YN_TOTCERTIFY) AS NVARCHAR(10))
                                END
	,       YN_L004			=   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN CASE WHEN SUM(CT.YN_L004) > 0 THEN 'O' ELSE '' END
                                WHEN 1 THEN CAST(SUM(CT.YN_L004) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CT.YN_L004) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CT.YN_L004) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CT.YN_L004) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CT.YN_L004) AS NVARCHAR(10))
                                END
	,       YN_L005			=   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN CASE WHEN SUM(CT.YN_L005) > 0 THEN 'O' ELSE '' END
                                WHEN 1 THEN CAST(SUM(CT.YN_L005) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CT.YN_L005) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CT.YN_L005) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CT.YN_L005) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CT.YN_L005) AS NVARCHAR(10))
                                END
	,       YN_L006			=   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN CASE WHEN SUM(CT.YN_L006) > 0 THEN 'O' ELSE '' END
                                WHEN 1 THEN CAST(SUM(CT.YN_L006) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CT.YN_L006) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CT.YN_L006) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CT.YN_L006) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CT.YN_L006) AS NVARCHAR(10))
                                END
	,       YN_L007			=   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN CASE WHEN SUM(CT.YN_L007) > 0 THEN 'O' ELSE '' END
                                WHEN 1 THEN CAST(SUM(CT.YN_L007) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CT.YN_L007) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CT.YN_L007) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CT.YN_L007) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CT.YN_L007) AS NVARCHAR(10))
                                END
	,       YN_L008			=   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN CASE WHEN SUM(CT.YN_L008) > 0 THEN 'O' ELSE '' END
                                WHEN 1 THEN CAST(SUM(CT.YN_L008) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CT.YN_L008) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CT.YN_L008) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CT.YN_L008) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CT.YN_L008) AS NVARCHAR(10))
                                END
	,       YN_L999			=   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN CASE WHEN SUM(CT.YN_L999) > 0 THEN 'O' ELSE '' END
                                WHEN 1 THEN CAST(SUM(CT.YN_L999) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CT.YN_L999) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CT.YN_L999) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CT.YN_L999) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CT.YN_L999) AS NVARCHAR(10))
                                END

    ,       CUR_PERSON      =   ISNULL(SUM(CT.CUR_PERSON), 0)
    ,       PRE_PERSON      =   ISNULL(SUM(CT.PRE_PERSON), 0)
    ,       PPR_PERSON      =   ISNULL(SUM(CT.PPR_PERSON), 0)


	-- 유자격 전체
	 ,       YN_LIFECERTIFY  =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN CASE WHEN SUM(CT.YN_LIFECERTIFY) > 0 THEN 1  ELSE 0 END
                                WHEN 1 THEN CAST(SUM(CT.YN_LIFECERTIFY) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CT.YN_LIFECERTIFY) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CT.YN_LIFECERTIFY) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CT.YN_LIFECERTIFY) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CT.YN_LIFECERTIFY) AS NVARCHAR(10))
                                END
    ,       YN_FIRECERTIFY  =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN CASE WHEN SUM(CT.YN_FIRECERTIFY) > 0 THEN 1 ELSE 0 END
                                WHEN 1 THEN CAST(SUM(CT.YN_FIRECERTIFY) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CT.YN_FIRECERTIFY) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CT.YN_FIRECERTIFY) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CT.YN_FIRECERTIFY) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CT.YN_FIRECERTIFY) AS NVARCHAR(10))
                                END
    ,       YN_ALLCERTIFY   =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN CASE WHEN SUM(CT.YN_ALLCERTIFY) > 0 THEN 1 ELSE 0 END
                                WHEN 1 THEN CAST(SUM(CT.YN_ALLCERTIFY) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CT.YN_ALLCERTIFY) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CT.YN_ALLCERTIFY) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CT.YN_ALLCERTIFY) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CT.YN_ALLCERTIFY) AS NVARCHAR(10))
                                END
		-- 유자격 (FP)
 ,       YN_LIFECERTIFY_FP  =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN CASE WHEN SUM(CT.YN_LIFECERTIFY_FP) > 0 THEN 1 ELSE 0 END
                                WHEN 1 THEN CAST(SUM(CT.YN_LIFECERTIFY_FP) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CT.YN_LIFECERTIFY_FP) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CT.YN_LIFECERTIFY_FP) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CT.YN_LIFECERTIFY_FP) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CT.YN_LIFECERTIFY_FP) AS NVARCHAR(10))
                                END
    ,       YN_FIRECERTIFY_FP  =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN CASE WHEN SUM(CT.YN_FIRECERTIFY_FP) > 0 THEN 1 ELSE 0 END
                                WHEN 1 THEN CAST(SUM(CT.YN_FIRECERTIFY_FP) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CT.YN_FIRECERTIFY_FP) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CT.YN_FIRECERTIFY_FP) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CT.YN_FIRECERTIFY_FP) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CT.YN_FIRECERTIFY_FP) AS NVARCHAR(10))
                                END
    ,       YN_ALLCERTIFY_FP   =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN CASE WHEN SUM(CT.YN_ALLCERTIFY_FP) > 0 THEN 1 ELSE 0 END
                                WHEN 1 THEN CAST(SUM(CT.YN_ALLCERTIFY_FP) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CT.YN_ALLCERTIFY_FP) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CT.YN_ALLCERTIFY_FP) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CT.YN_ALLCERTIFY_FP) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CT.YN_ALLCERTIFY_FP) AS NVARCHAR(10))
                                END

  -- 사용인..전체
    ,       CURTOT000_CNT   =   ISNULL(SUM(CT.CURTOT000_CNT), 0)
    ,       CURTOT100_CNT   =   ISNULL(SUM(CT.CURTOT100_CNT), 0)
    ,       CURTOT200_CNT   =   ISNULL(SUM(CT.CURTOT200_CNT), 0)
  -- 사용인 FP
    ,       CURDUP000_CNT   =   ISNULL(SUM(CT.CURDUP000_CNT), 0)   -- 사용인(전체) 
    ,       CURDUP100_CNT   =   ISNULL(SUM(CT.CURDUP100_CNT), 0)   -- 사용인(fp) - 생보
    ,       CURDUP200_CNT   =   ISNULL(SUM(CT.CURDUP200_CNT), 0)   -- 사용인(fp) - 손보

    ,       ISR101_CODE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MAX(CT.ISR101_CODE)
                                WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR101_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR101_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR101_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR101_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR101_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                END
    ,       ISR101_DATE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN REPLACE(
                                            SUBSTRING(MAX(CT.ISR101_DATE), 1, 4)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR101_DATE), 5, 2)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR101_DATE), 7, 2)
                                            , '--', '')
                                /*WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR101_DATE, '') = '' THEN '' ELSE '' END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR101_DATE, '') = '' THEN '' ELSE '' END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR101_DATE, '') = '' THEN '' ELSE '' END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR101_DATE, '') = '' THEN '' ELSE '' END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR101_DATE, '') = '' THEN '' ELSE '' END) AS NVARCHAR(10))
								*/
								else ''
                                END
    ,       ISR102_CODE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MAX(CT.ISR102_CODE)
                                WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR102_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR102_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR102_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR102_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR102_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                END
    ,       ISR102_DATE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN REPLACE(
                                            SUBSTRING(MAX(CT.ISR102_DATE), 1, 4)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR102_DATE), 5, 2)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR102_DATE), 7, 2)
                                            , '--', '')
                                /*WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR102_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR102_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR102_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR102_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR102_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))*/
								else ''
                                END
    ,       ISR103_CODE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MAX(CT.ISR103_CODE)
                                WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR103_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR103_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR103_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR103_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR103_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                END
    ,       ISR103_DATE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN REPLACE(
                                            SUBSTRING(MAX(CT.ISR103_DATE), 1, 4)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR103_DATE), 5, 2)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR103_DATE), 7, 2)
                                            , '--', '')
                                /*WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR103_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR103_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR103_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR103_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR103_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))*/
								else ''
                                END
    ,       ISR104_CODE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MAX(CT.ISR104_CODE)
                                WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR104_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR104_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR104_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR104_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR104_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                END
    ,       ISR104_DATE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN REPLACE(
                                            SUBSTRING(MAX(CT.ISR104_DATE), 1, 4)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR104_DATE), 5, 2)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR104_DATE), 7, 2)
                                            , '--', '')
                               /* WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR104_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR104_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR104_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR104_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR104_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))*/
								else ''
                                END
    ,       ISR105_CODE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MAX(CT.ISR105_CODE)
                                WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR105_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR105_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR105_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR105_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR105_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                END
    ,       ISR105_DATE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN REPLACE(
                                            SUBSTRING(MAX(CT.ISR105_DATE), 1, 4)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR105_DATE), 5, 2)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR105_DATE), 7, 2)
                                            , '--', '')
                               /* WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR105_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR105_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR105_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR105_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR105_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))*/
								else ''
                                END
    ,       ISR106_CODE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MAX(CT.ISR106_CODE)
                                WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR106_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR106_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR106_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR106_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR106_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                END
    ,       ISR106_DATE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN REPLACE(
                                            SUBSTRING(MAX(CT.ISR106_DATE), 1, 4)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR106_DATE), 5, 2)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR106_DATE), 7, 2)
                                            , '--', '')
                                /*WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR106_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR106_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR106_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR106_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR106_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))*/
								else ''
                                END
    ,       ISR107_CODE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MAX(CT.ISR107_CODE)
                                WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR107_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR107_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR107_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR107_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR107_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                END
    ,       ISR107_DATE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN REPLACE(
                                            SUBSTRING(MAX(CT.ISR107_DATE), 1, 4)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR107_DATE), 5, 2)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR107_DATE), 7, 2)
                                            , '--', '')
                               /* WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR107_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR107_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR107_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR107_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR107_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))*/
								else ''
                                END
    ,       ISR108_CODE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MAX(CT.ISR108_CODE)
                                WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR108_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR108_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR108_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR108_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR108_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10)) 
                                END
    ,       ISR108_DATE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN REPLACE(
                                            SUBSTRING(MAX(CT.ISR108_DATE), 1, 4)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR108_DATE), 5, 2)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR108_DATE), 7, 2)
                                            , '--', '')
                                /*WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR108_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR108_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR108_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR108_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR108_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))*/
								else ''
                                END
    ,       ISR109_CODE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MAX(CT.ISR109_CODE)
                                WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR109_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR109_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR109_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR109_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR109_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10)) 
                                END
    ,       ISR109_DATE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN REPLACE(
                                            SUBSTRING(MAX(CT.ISR109_DATE), 1, 4)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR109_DATE), 5, 2)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR109_DATE), 7, 2)
                                            , '--', '')
                                /*WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR109_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR109_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR109_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR109_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR109_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))*/
								else ''
                                END
    ,       ISR110_CODE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MAX(CT.ISR110_CODE)
                                WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR110_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR110_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR110_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR110_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR110_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                END
    ,       ISR110_DATE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN REPLACE(
                                            SUBSTRING(MAX(CT.ISR110_DATE), 1, 4)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR110_DATE), 5, 2)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR110_DATE), 7, 2)
                                            , '--', '')
                                /*WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR110_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR110_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR110_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR110_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR110_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))*/
								else ''
                                END
    ,       ISR111_CODE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MAX(CT.ISR111_CODE)
                                WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR111_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR111_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR111_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR111_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR111_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                END
    ,       ISR111_DATE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN REPLACE(
                                            SUBSTRING(MAX(CT.ISR111_DATE), 1, 4)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR111_DATE), 5, 2)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR111_DATE), 7, 2)
                                            , '--', '')
                                /*WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR111_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR111_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR111_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR111_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR111_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))*/
								else ''
                                END
    ,       ISR112_CODE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MAX(CT.ISR112_CODE)
                                WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR112_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR112_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR112_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR112_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR112_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                END
    ,       ISR112_DATE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN REPLACE(
                                            SUBSTRING(MAX(CT.ISR112_DATE), 1, 4)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR112_DATE), 5, 2)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR112_DATE), 7, 2)
                                            , '--', '')
                                /*WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR112_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR112_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR112_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR112_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR112_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))*/
								else ''
                                END
    ,       ISR113_CODE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MAX(CT.ISR113_CODE)
                                WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR113_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR113_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR113_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR113_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR113_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                END
    ,       ISR113_DATE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN REPLACE(
                                            SUBSTRING(MAX(CT.ISR113_DATE), 1, 4)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR113_DATE), 5, 2)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR113_DATE), 7, 2)
                                            , '--', '')
                                /*WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR113_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR113_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR113_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR113_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR113_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))*/
								else ''
                                END
    ,       ISR114_CODE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MAX(CT.ISR114_CODE)
                                WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR114_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR114_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR114_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR114_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR114_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                END
    ,       ISR114_DATE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN REPLACE(
                                            SUBSTRING(MAX(CT.ISR114_DATE), 1, 4)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR114_DATE), 5, 2)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR114_DATE), 7, 2)
                                            , '--', '')
                                /*WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR114_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR114_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR114_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR114_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR114_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))*/
								else ''
                                END
    ,       ISR115_CODE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MAX(CT.ISR115_CODE)
                                WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR115_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR115_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR115_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR115_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR115_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                END
    ,       ISR115_DATE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN REPLACE(
                                            SUBSTRING(MAX(CT.ISR115_DATE), 1, 4)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR115_DATE), 5, 2)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR115_DATE), 7, 2)
                                            , '--', '')
                                /*WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR115_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR115_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR115_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR115_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR115_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))*/
								else ''
                                END
    ,       ISR116_CODE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MAX(CT.ISR116_CODE)
                                WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR116_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR116_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR116_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR116_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR116_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                END
    ,       ISR116_DATE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN REPLACE(
                                            SUBSTRING(MAX(CT.ISR116_DATE), 1, 4)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR116_DATE), 5, 2)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR116_DATE), 7, 2)
                                            , '--', '')
                                /*WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR116_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR116_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR116_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR116_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR116_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))*/
								else ''
                                END
    ,       ISR117_CODE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MAX(CT.ISR117_CODE)
                                WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR117_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR117_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR117_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR117_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR117_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                END
    ,       ISR117_DATE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN REPLACE(
                                            SUBSTRING(MAX(CT.ISR117_DATE), 1, 4)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR117_DATE), 5, 2)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR117_DATE), 7, 2)
                                            , '--', '')
                                /*WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR117_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR117_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR117_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR117_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR117_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))*/
								else ''
                                END
    ,       ISR118_CODE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MAX(CT.ISR118_CODE)
                                WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR118_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR118_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR118_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR118_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR118_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                END
    ,       ISR118_DATE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN REPLACE(
                                            SUBSTRING(MAX(CT.ISR118_DATE), 1, 4)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR118_DATE), 5, 2)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR118_DATE), 7, 2)
                                            , '--', '')
                                /*WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR118_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR118_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR118_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR118_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR118_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))*/
								else ''
                                END
    ,       ISR119_CODE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MAX(CT.ISR119_CODE)
                                WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR119_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR119_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR119_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR119_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR119_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                END
    ,       ISR119_DATE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN REPLACE(
                                            SUBSTRING(MAX(CT.ISR119_DATE), 1, 4)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR119_DATE), 5, 2)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR119_DATE), 7, 2)
                                            , '--', '')
                                /*WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR119_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR119_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR119_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR119_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR119_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))*/
								else ''
                                END

	,       ISR120_CODE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MAX(CT.ISR120_CODE)
                                WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR120_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR120_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR120_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR120_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR120_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                END
    ,       ISR120_DATE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN REPLACE(
                                            SUBSTRING(MAX(CT.ISR120_DATE), 1, 4)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR120_DATE), 5, 2)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR120_DATE), 7, 2)
                                            , '--', '')
                                /*WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR120_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR120_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR120_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR120_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR120_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))*/
								else ''
                                END


  ,       ISR121_CODE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MAX(CT.ISR121_CODE)
                                WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR121_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR121_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR121_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR121_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR121_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                END
    ,       ISR121_DATE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN REPLACE(
                                            SUBSTRING(MAX(CT.ISR121_DATE), 1, 4)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR121_DATE), 5, 2)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR121_DATE), 7, 2)
                                            , '--', '')
                                /*WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR121_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR121_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR121_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR121_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR121_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))*/
								else ''
                                END

  ,       ISR122_CODE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MAX(CT.ISR122_CODE)
                                WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR122_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR122_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR122_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR122_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR122_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                END
    ,       ISR122_DATE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN REPLACE(
                                            SUBSTRING(MAX(CT.ISR122_DATE), 1, 4)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR122_DATE), 5, 2)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR122_DATE), 7, 2)
                                            , '--', '')
                               /* WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR122_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR122_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR122_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR122_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR122_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))*/
								else ''
                                END



    ,       ISR201_CODE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MAX(CT.ISR201_CODE)
                                WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR201_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR201_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR201_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR201_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR201_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                END
    ,       ISR201_DATE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN REPLACE(
                                            SUBSTRING(MAX(CT.ISR201_DATE), 1, 4)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR201_DATE), 5, 2)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR201_DATE), 7, 2)
                                            , '--', '')
                                /*WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR201_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR201_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR201_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR201_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR201_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))*/
								else ''
                                END
    ,       ISR202_CODE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MAX(CT.ISR202_CODE)
                                WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR202_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR202_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR202_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR202_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR202_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                END
    ,       ISR202_DATE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN REPLACE(
                                            SUBSTRING(MAX(CT.ISR202_DATE), 1, 4)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR202_DATE), 5, 2)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR202_DATE), 7, 2)
                                            , '--', '')
                                /*WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR202_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR202_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR202_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR202_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR202_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))*/
								else ''
                                END
    ,       ISR203_CODE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MAX(CT.ISR203_CODE)
                                WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR203_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR203_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR203_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR203_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR203_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                END
    ,       ISR203_DATE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN REPLACE(
                                            SUBSTRING(MAX(CT.ISR203_DATE), 1, 4)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR203_DATE), 5, 2)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR203_DATE), 7, 2)
                                            , '--', '')
                                /*WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR203_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR203_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR203_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR203_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR203_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))*/
								else ''
                                END
    ,       ISR204_CODE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MAX(CT.ISR204_CODE)
                                WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR204_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR204_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR204_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR204_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR204_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                END
    ,       ISR204_DATE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN REPLACE(
                                            SUBSTRING(MAX(CT.ISR204_DATE), 1, 4)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR204_DATE), 5, 2)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR204_DATE), 7, 2)
                                            , '--', '')
                                /*WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR204_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR204_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR204_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR204_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR204_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))*/
								else ''
                                END
    ,       ISR205_CODE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MAX(CT.ISR205_CODE)
                                WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR205_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR205_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR205_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR205_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR205_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                END
    ,       ISR205_DATE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN REPLACE(
                                            SUBSTRING(MAX(CT.ISR205_DATE), 1, 4)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR205_DATE), 5, 2)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR205_DATE), 7, 2)
                                            , '--', '')
                                /*WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR205_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR205_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR205_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR205_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR205_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))*/
								else ''
                                END
    ,       ISR206_CODE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MAX(CT.ISR206_CODE)
                                WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR206_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR206_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR206_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR206_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR206_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                END
    ,       ISR206_DATE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN REPLACE(
                                            SUBSTRING(MAX(CT.ISR206_DATE), 1, 4)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR206_DATE), 5, 2)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR206_DATE), 7, 2)
                                            , '--', '')
                                /*WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR206_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR206_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR206_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR206_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR206_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))*/
								else ''
                                END
    ,       ISR207_CODE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MAX(CT.ISR207_CODE)
                                WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR207_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR207_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR207_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR207_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR207_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                END
    ,       ISR207_DATE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN REPLACE(
                                            SUBSTRING(MAX(CT.ISR207_DATE), 1, 4)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR207_DATE), 5, 2)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR207_DATE), 7, 2)
                                            , '--', '')
                                /*WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR207_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR207_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR207_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR207_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR207_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))*/
								else ''
                                END
    ,       ISR208_CODE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MAX(CT.ISR208_CODE)
                                WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR208_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR208_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR208_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR208_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR208_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                END
    ,       ISR208_DATE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN REPLACE(
                                            SUBSTRING(MAX(CT.ISR208_DATE), 1, 4)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR208_DATE), 5, 2)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR208_DATE), 7, 2)
                                            , '--', '')
                                /*WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR208_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR208_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR208_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR208_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR208_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))*/
								else ''
                                END
    ,       ISR209_CODE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MAX(CT.ISR209_CODE)
                                WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR209_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR209_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR209_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR209_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR209_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                END
    ,       ISR209_DATE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN REPLACE(
                                            SUBSTRING(MAX(CT.ISR209_DATE), 1, 4)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR209_DATE), 5, 2)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR209_DATE), 7, 2)
                                            , '--', '')
                                /*WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR209_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR209_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR209_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR209_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR209_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))*/
								else ''
                                END
    ,       ISR210_CODE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MAX(CT.ISR210_CODE)
                                WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR210_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR210_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR210_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR210_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR210_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                END
    ,       ISR210_DATE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN REPLACE(
                                            SUBSTRING(MAX(CT.ISR210_DATE), 1, 4)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR210_DATE), 5, 2)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR210_DATE), 7, 2)
                                            , '--', '')
                                /*WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR210_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR210_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR210_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR210_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR210_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))*/
								else ''
                                END
    ,       ISR211_CODE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MAX(CT.ISR211_CODE)
                                WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR211_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR211_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR211_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR211_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR211_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                END
    ,       ISR211_DATE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN REPLACE(
                                            SUBSTRING(MAX(CT.ISR211_DATE), 1, 4)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR211_DATE), 5, 2)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR211_DATE), 7, 2)
                                            , '--', '')
                                /*WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR211_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR211_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR211_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR211_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR211_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))*/
								else ''
                                END

	 ,       ISR212_CODE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN MAX(CT.ISR212_CODE)
                                WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR212_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR212_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR212_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR212_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR212_CODE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                END
    ,       ISR212_DATE     =   CASE (GROUPING(BR.본부) + GROUPING(BR.지사) + GROUPING(BR.지점) + GROUPING(BR.팀) + GROUPING(HU.사원코드))
                                WHEN 0 THEN REPLACE(
                                            SUBSTRING(MAX(CT.ISR212_DATE), 1, 4)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR212_DATE), 5, 2)
                                        +   '-'
                                        +   SUBSTRING(MAX(CT.ISR212_DATE), 7, 2)
                                            , '--', '')
                                /*WHEN 1 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR212_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 2 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR212_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 3 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR212_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 4 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR212_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))
                                WHEN 5 THEN CAST(SUM(CASE WHEN ISNULL(CT.ISR212_DATE, '') = '' THEN 0 ELSE 1 END) AS NVARCHAR(10))*/
								else ''
                                END

    FROM    CTE_ENROLLMENT_A                        CT
            LEFT OUTER JOIN 사원마스터v             HU(nolock)  ON  CT.NO_EMP = HU.사원코드		
            LEFT OUTER JOIN 사원_상세1              HD(nolock)  ON  HU.사원코드 = HD.사원코드	            
            LEFT OUTER JOIN SY_HRCODE               S1(nolock)  ON  S1.CL_CODE = 'IS10' AND HU.직책코드 = S1.CD_CODE

			INNER JOIN F_ORG_TopDown(@점포코드)	 BR on HU.직상점포코드 = BR.점포코드
           /* LEFT OUTER JOIN (
                            --점포 건제순
                            SELECT  DV.점포코드	AS CD_DEPT
                            ,       CAST(ROW_NUMBER()OVER (ORDER BY MIN(DV.순서3)) AS NVARCHAR(5))    AS ROW_NUM
                            FROM    점포마스터               AC(nolock)				--IS_ACCCOMPANY
                                    
                                    LEFT OUTER JOIN 점포마스터     DV  ON  AC.직상점포코드 = DV.점포코드
                            WHERE   1=1
                            AND     AC.점포영업유무 = 'T'
							AND		AC.점포코드 NOT IN ('0000000001')
                            AND     AC.점포코드 IS NOT NULL
                            GROUP BY DV.점포코드
                            )                       SS  ON  BR.지사 = SS.CD_DEPT*/
    WHERE   1=1
    --AND       CT.YN_LEASEDISPLAY = 'T'
    GROUP BY BR.본부, BR.지사, BR.지점, BR.팀, HU.사원코드
    WITH  ROLLUP
    --HAVING (GROUPING(RG.CD_DEPT) + GROUPING(DV.CD_DEPT) + GROUPING(BR.CD_DEPT) + GROUPING(TG.BR_TEAMCODE)) > 0
    )

    SELECT  AA.* -- into   tmp_fp입보현황
    FROM    (
            SELECT  *
            FROM    CTE_ENROLLMENT_B
            WHERE   1=1
            AND     ROW_LEVEL = '1'
            --AND       YN_DISPLAY = 'T'
            OR      (
                            ROW_LEVEL = '2'
                    --AND       YN_DISPLAY = 'T'
					AND		(len(@본부코드)=0 OR CD_REGION = @본부코드)

                    )
           /* OR      (
                            ROW_LEVEL = '3'
                    --AND       YN_DISPLAY = 'T'
                    AND		(len(@본부코드)=0 OR CD_REGION = @본부코드)

					AND		(len(@지사코드)=0 OR CD_DIVISION = @지사코드)
                    ) */
            OR      (
                            ROW_LEVEL = '4'
                    --AND       YN_DISPLAY = 'T'
                    AND		(len(@본부코드)=0 OR CD_REGION = @본부코드)

					--AND		(len(@지사코드)=0 OR CD_DIVISION = @지사코드)

					AND		(len(@지점코드)=0 OR CD_BRANCH = @지점코드)
                    )
					
            OR      (
                            ROW_LEVEL = '5'
                    --AND       YN_DISPLAY = 'T'
                    AND		(len(@본부코드)=0 OR CD_REGION = @본부코드)

					--AND		(len(@지사코드)=0 OR CD_DIVISION = @지사코드)

					AND		(len(@지점코드)=0 OR CD_BRANCH = @지점코드)

					AND		(len(@팀코드)=0 OR CD_TEAM = @팀코드)
                    )
            OR      (
                            ROW_LEVEL = '6'
                    --AND       YN_DISPLAY = 'T'
                    AND		(len(@본부코드)=0 OR CD_REGION = @본부코드)

					--AND		(len(@지사코드)=0 OR CD_DIVISION = @지사코드)

					AND		(len(@지점코드)=0 OR CD_BRANCH = @지점코드)

					AND		(len(@팀코드)=0 OR CD_TEAM = @팀코드)
                    )
            ) AA
    ORDER BY AA.NO_SORT1
   -- ,       AA.NO_SORT2
   -- ,       AA.CD_TEAM
    ,       AA.ROW_LEVEL
    ,       AA.CD_JOBRES
    ,       AA.NO_EMP
    ;
END


