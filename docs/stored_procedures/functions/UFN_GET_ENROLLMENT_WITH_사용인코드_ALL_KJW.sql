-- Type: SQL_INLINE_TABLE_VALUED_FUNCTION

 
CREATE FUNCTION [dbo].[UFN_GET_ENROLLMENT_WITH_사용인코드_ALL_KJW]
/*========================================================*/
-- 작성일	:	2016.06.17
-- 작성자	:	BSPARK
-- 설명		:	원수사 등록 FP코드로 재적인 조회
-- 변경이력	:	
-- SELECT * FROM  DBO.[UFN_GET_ENROLLMENT_WITH_사용인코드_ALL_KJW]('20171131')
--              2016.02.12  김종원  생보만유자격/ 손보만유자격/ 생손보 유자격(모두소유) 로 구분하기 위해
--                                  UFN_GET_ENROLLMENT_WITH_JOINCODE_ALL 를 가공함.
--
/*========================================================*/

/*
 *
SELECT  J.*
FROM    DBO.[UFN_GET_ENROLLMENT_WITH_사용인코드_ALL_KJW]('20151231')    J
WHERE   1=1
AND     J.NO_EMP IN (
                        '216963'
                    ,   '214104'
                    )
;

SELECT
        J.CD_DEPT
,       J.NO_EMP
,       J.YN_LIFECERTIFY
,       J.YN_FIRECERTIFY
,       J.YN_ALLCERTIFY
,       ISNULL(
            J.ISR101_CNT + J.ISR102_CNT + J.ISR103_CNT + J.ISR104_CNT + J.ISR105_CNT
        +   J.ISR106_CNT + J.ISR107_CNT + J.ISR108_CNT + J.ISR109_CNT + J.ISR110_CNT
        +   J.ISR111_CNT + J.ISR112_CNT + J.ISR113_CNT + J.ISR114_CNT + J.ISR115_CNT
        +   J.ISR116_CNT + J.ISR117_CNT + J.ISR118_CNT + J.ISR119_CNT
        , 0)    AS  ISR1_CNT
,       ISNULL(
        +   J.ISR201_CNT + J.ISR202_CNT + J.ISR203_CNT + J.ISR204_CNT + J.ISR205_CNT
        +   J.ISR206_CNT + J.ISR207_CNT + J.ISR208_CNT + J.ISR209_CNT + J.ISR210_CNT
        +   J.ISR211_CNT
        , 0)    AS  ISR2_CNT

,       CASE WHEN   (
                    ISNULL(
                        J.ISR101_CNT + J.ISR102_CNT + J.ISR103_CNT + J.ISR104_CNT + J.ISR105_CNT
                    +   J.ISR106_CNT + J.ISR107_CNT + J.ISR108_CNT + J.ISR109_CNT + J.ISR110_CNT
                    +   J.ISR111_CNT + J.ISR112_CNT + J.ISR113_CNT + J.ISR114_CNT + J.ISR115_CNT
                    +   J.ISR116_CNT + J.ISR117_CNT + J.ISR118_CNT + J.ISR119_CNT
                    , 0) > 0
                    OR  ISNULL(J.YN_LIFECERTIFY, 0) > 0
					)
                    AND
                    (
					ISNULL(
                    +   J.ISR201_CNT + J.ISR202_CNT + J.ISR203_CNT + J.ISR204_CNT + J.ISR205_CNT
                    +   J.ISR206_CNT + J.ISR207_CNT + J.ISR208_CNT + J.ISR209_CNT + J.ISR210_CNT
                    +   J.ISR211_CNT
                    , 0) = 0
                    AND ISNULL(J.YN_FIRECERTIFY, 0) = 0
					)
        THEN 1 ELSE 0 END   AS  ISR1_YN
,       CASE WHEN   (
                    ISNULL(
                        J.ISR101_CNT + J.ISR102_CNT + J.ISR103_CNT + J.ISR104_CNT + J.ISR105_CNT
                    +   J.ISR106_CNT + J.ISR107_CNT + J.ISR108_CNT + J.ISR109_CNT + J.ISR110_CNT
                    +   J.ISR111_CNT + J.ISR112_CNT + J.ISR113_CNT + J.ISR114_CNT + J.ISR115_CNT
                    +   J.ISR116_CNT + J.ISR117_CNT + J.ISR118_CNT + J.ISR119_CNT
                    , 0) = 0
                    AND ISNULL(J.YN_LIFECERTIFY, 0) = 0
					)
                    AND
                    (
					ISNULL(
                    +   J.ISR201_CNT + J.ISR202_CNT + J.ISR203_CNT + J.ISR204_CNT + J.ISR205_CNT
                    +   J.ISR206_CNT + J.ISR207_CNT + J.ISR208_CNT + J.ISR209_CNT + J.ISR210_CNT
                    +   J.ISR211_CNT
                    , 0) > 0
                    OR  ISNULL(J.YN_FIRECERTIFY, 0) > 0
					)
        THEN 1 ELSE 0 END   AS  ISR2_YN
,       CASE WHEN   (
                    ISNULL(
                        J.ISR101_CNT + J.ISR102_CNT + J.ISR103_CNT + J.ISR104_CNT + J.ISR105_CNT
                    +   J.ISR106_CNT + J.ISR107_CNT + J.ISR108_CNT + J.ISR109_CNT + J.ISR110_CNT
                    +   J.ISR111_CNT + J.ISR112_CNT + J.ISR113_CNT + J.ISR114_CNT + J.ISR115_CNT
                    +   J.ISR116_CNT + J.ISR117_CNT + J.ISR118_CNT + J.ISR119_CNT
                    , 0) > 0
                    AND ISNULL(J.YN_LIFECERTIFY, 0) > 0
					)
                    AND
                    (
					ISNULL(
                    +   J.ISR201_CNT + J.ISR202_CNT + J.ISR203_CNT + J.ISR204_CNT + J.ISR205_CNT
                    +   J.ISR206_CNT + J.ISR207_CNT + J.ISR208_CNT + J.ISR209_CNT + J.ISR210_CNT
                    +   J.ISR211_CNT
                    , 0) > 0
                    OR  ISNULL(J.YN_FIRECERTIFY, 0) > 0
					)
        THEN 1 ELSE 0 END   AS  ISR_YN

FROM    DBO.[UFN_GET_ENROLLMENT_WITH_JOINCODE_ALL_KJW]('20151231')    J
WHERE   1=1
AND     J.NO_EMP IN (
                        '216963'
                    ,   '214104'
                    )
;

 *
 */

(
 @CUR_MON_E             AS  NVARCHAR(8)
)

RETURNS TABLE
AS
 
	RETURN
    SELECT
            A.CD_DEPT
    ,       A.NO_EMP
    ,       A.BR_TEAMCODE
    ,       A.DT_COENT
    ,       A.DT_RETIRE
    ,       A.YN_SPECIALS
    ,       A.YN_LEASEDISPLAY
    ,       A.DT_BIRTH
    ,       A.NO_SOCIETY
    ,       A.DT_APPOINTED
    ,       A.YN_SPECIAL
    ,       A.YN_INFOUSEAGREE

    -- 생,손,생손
    --,       A.YN_LIFECERTIFY
    --,       A.YN_FIRECERTIFY
    ,       CASE WHEN A.YN_LIFECERTIFY > 0 AND A.YN_FIRECERTIFY = 0 THEN 1 ELSE 0 END   AS  YN_LIFECERTIFY
    ,       CASE WHEN A.YN_LIFECERTIFY = 0 AND A.YN_FIRECERTIFY > 0 THEN 1 ELSE 0 END   AS  YN_FIRECERTIFY
    ,       CASE WHEN A.YN_LIFECERTIFY > 0 AND A.YN_FIRECERTIFY > 0 THEN 1 ELSE 0 END   AS  YN_ALLCERTIFY

/*
    ,       CASE WHEN   (
                        ISNULL(
                            A.ISR101_CNT + A.ISR102_CNT + A.ISR103_CNT + A.ISR104_CNT + A.ISR105_CNT
                        +   A.ISR106_CNT + A.ISR107_CNT + A.ISR108_CNT + A.ISR109_CNT + A.ISR110_CNT
                        +   A.ISR111_CNT + A.ISR112_CNT + A.ISR113_CNT + A.ISR114_CNT + A.ISR115_CNT
                        +   A.ISR116_CNT + A.ISR117_CNT + A.ISR118_CNT + A.ISR119_CNT
                        , 0) > 0
                        OR  ISNULL(A.YN_LIFECERTIFY, 0) > 0
                        )
                        AND
                        (
                        ISNULL(
                        +   A.ISR201_CNT + A.ISR202_CNT + A.ISR203_CNT + A.ISR204_CNT + A.ISR205_CNT
                        +   A.ISR206_CNT + A.ISR207_CNT + A.ISR208_CNT + A.ISR209_CNT + A.ISR210_CNT
                        +   A.ISR211_CNT
                        , 0) = 0
                        AND ISNULL(A.YN_FIRECERTIFY, 0) = 0
                        )
            THEN 1 ELSE 0 END   AS  YN_LIFECERTIFY
    ,       CASE WHEN   (
                        ISNULL(
                            A.ISR101_CNT + A.ISR102_CNT + A.ISR103_CNT + A.ISR104_CNT + A.ISR105_CNT
                        +   A.ISR106_CNT + A.ISR107_CNT + A.ISR108_CNT + A.ISR109_CNT + A.ISR110_CNT
                        +   A.ISR111_CNT + A.ISR112_CNT + A.ISR113_CNT + A.ISR114_CNT + A.ISR115_CNT
                        +   A.ISR116_CNT + A.ISR117_CNT + A.ISR118_CNT + A.ISR119_CNT
                        , 0) = 0
                        AND ISNULL(A.YN_LIFECERTIFY, 0) = 0
                        )
                        AND
                        (
                        ISNULL(
                        +   A.ISR201_CNT + A.ISR202_CNT + A.ISR203_CNT + A.ISR204_CNT + A.ISR205_CNT
                        +   A.ISR206_CNT + A.ISR207_CNT + A.ISR208_CNT + A.ISR209_CNT + A.ISR210_CNT
                        +   A.ISR211_CNT
                        , 0) > 0
                        OR  ISNULL(A.YN_FIRECERTIFY, 0) > 0
                        )
            THEN 1 ELSE 0 END   AS  YN_FIRECERTIFY
    ,       CASE WHEN   (
                        ISNULL(
                            A.ISR101_CNT + A.ISR102_CNT + A.ISR103_CNT + A.ISR104_CNT + A.ISR105_CNT
                        +   A.ISR106_CNT + A.ISR107_CNT + A.ISR108_CNT + A.ISR109_CNT + A.ISR110_CNT
                        +   A.ISR111_CNT + A.ISR112_CNT + A.ISR113_CNT + A.ISR114_CNT + A.ISR115_CNT
                        +   A.ISR116_CNT + A.ISR117_CNT + A.ISR118_CNT + A.ISR119_CNT
                        , 0) > 0
                        OR  ISNULL(A.YN_LIFECERTIFY, 0) > 0
                        )
                        AND
                        (
                        ISNULL(
                        +   A.ISR201_CNT + A.ISR202_CNT + A.ISR203_CNT + A.ISR204_CNT + A.ISR205_CNT
                        +   A.ISR206_CNT + A.ISR207_CNT + A.ISR208_CNT + A.ISR209_CNT + A.ISR210_CNT
                        +   A.ISR211_CNT
                        , 0) > 0
                        OR  ISNULL(A.YN_FIRECERTIFY, 0) > 0
                        )
            THEN 1 ELSE 0 END   AS  YN_ALLCERTIFY
*/

    ,       A.PERSON_CNT
    ,       A.ISR101_CNT
    ,       A.ISR101_CODE
    ,       A.ISR101_DATE
    ,       A.ISR102_CNT
    ,       A.ISR102_CODE
    ,       A.ISR102_DATE
    ,       A.ISR103_CNT
    ,       A.ISR103_CODE
    ,       A.ISR103_DATE
    ,       A.ISR104_CNT
    ,       A.ISR104_CODE
    ,       A.ISR104_DATE
    ,       A.ISR105_CNT
    ,       A.ISR105_CODE
    ,       A.ISR105_DATE
    ,       A.ISR106_CNT
    ,       A.ISR106_CODE
    ,       A.ISR106_DATE
    ,       A.ISR107_CNT
    ,       A.ISR107_CODE
    ,       A.ISR107_DATE
    ,       A.ISR108_CNT
    ,       A.ISR108_CODE
    ,       A.ISR108_DATE
    ,       A.ISR109_CNT
    ,       A.ISR109_CODE
    ,       A.ISR109_DATE
    ,       A.ISR110_CNT
    ,       A.ISR110_CODE
    ,       A.ISR110_DATE
    ,       A.ISR111_CNT
    ,       A.ISR111_CODE
    ,       A.ISR111_DATE
    ,       A.ISR112_CNT
    ,       A.ISR112_CODE
    ,       A.ISR112_DATE
    ,       A.ISR113_CNT
    ,       A.ISR113_CODE
    ,       A.ISR113_DATE
    ,       A.ISR114_CNT
    ,       A.ISR114_CODE
    ,       A.ISR114_DATE
    ,       A.ISR115_CNT
    ,       A.ISR115_CODE
    ,       A.ISR115_DATE
    ,       A.ISR116_CNT
    ,       A.ISR116_CODE
    ,       A.ISR116_DATE
    ,       A.ISR117_CNT
    ,       A.ISR117_CODE
    ,       A.ISR117_DATE
    ,       A.ISR118_CNT
    ,       A.ISR118_CODE
    ,       A.ISR118_DATE
    ,       A.ISR119_CNT
    ,       A.ISR119_CODE
    ,       A.ISR119_DATE

	--		2017.01.04 처브라이프
	,       A.ISR120_CNT
	,       A.ISR120_CODE
    ,       A.ISR120_DATE

    ,       A.ISR201_CNT
    ,       A.ISR201_CODE
    ,       A.ISR201_DATE
    ,       A.ISR202_CNT
    ,       A.ISR202_CODE
    ,       A.ISR202_DATE
    ,       A.ISR203_CNT
    ,       A.ISR203_CODE
    ,       A.ISR203_DATE
    ,       A.ISR204_CNT
    ,       A.ISR204_CODE
    ,       A.ISR204_DATE
    ,       A.ISR205_CNT
    ,       A.ISR205_CODE
    ,       A.ISR205_DATE
    ,       A.ISR206_CNT
    ,       A.ISR206_CODE
    ,       A.ISR206_DATE
    ,       A.ISR207_CNT
    ,       A.ISR207_CODE
    ,       A.ISR207_DATE
    ,       A.ISR208_CNT
    ,       A.ISR208_CODE
    ,       A.ISR208_DATE
    ,       A.ISR209_CNT
    ,       A.ISR209_CODE
    ,       A.ISR209_DATE
    ,       A.ISR210_CNT
    ,       A.ISR210_CODE
    ,       A.ISR210_DATE
    ,       A.ISR211_CNT
    ,       A.ISR211_CODE
    ,       A.ISR211_DATE
    FROM    (
	--재적인(최소 한개의 미해촉된 FP코드 등록된 사원)
	SELECT	HU.점포코드										AS CD_DEPT
	,		JC.사원코드										AS NO_EMP
	,		HU.팀											AS BR_TEAMCODE
            --      2015.12.09 추가(S)
            ,       MAX(HU.입사일자)						AS DT_COENT
            ,       MAX(HU.퇴직일자)						AS DT_RETIRE
            ,       ISNULL(MAX(HD.특별위촉여부), 'F')		AS YN_SPECIALS
	,		MAX(
				CASE
				WHEN BR.과거조직코드 in 
				(
				'A000001',
				'A000002',
				'A000003',
				'A000004',
				'A000005',
				'A000006',
				'A000007',
				'A000008',
				'A000009',
				'A000101',
				'A001000',
				'A001100',
				'A001110',
				'A001111',
				'A001112',
				'A001113',
				'A001200',
				'A001210',
				'A001211',
				'A001220',
				'A001221',
				'A001300',
				'A002000',
				'A002100',
				'A002110',
				'A002111',
				'A002120',
				'A002130',
				'A003000',
				'A003100',
				'A003200',
				'A004000',
				'A004100',
				'A004200'
				)			THEN 'T'
				WHEN BR.과거조직코드 in
				(
				'A900000',
				'A901000',
				'A901001',
				'A901002',
				'A901003',
				'A902001',
				'A902002',
				'A902003',
				'A903000',
				'A903001',
				'A904000',
				'A904001',
				'A904002',
				'A905000',
				'A905001',
				'A905002',
				'A905003',
				'A905004',
				'A905005',
				'A906000',
				'A906001'
				)			THEN
							CASE WHEN BR.과거조직코드 in
							(
							'A905000',
							'A905001',
							'A905002',
							'A905003',
							'A905004',
							'A905005'
							)			THEN BR.점포영업유무 ELSE 'F' END
				ELSE BR.점포영업유무
				END	)							AS YN_LEASEDISPLAY		--영업중인 점포만 보이게 2012.11.14	박종규 차장님

	,		MAX(BR.설립승인일)								AS DT_BIRTH
	,		MAX(BR.협회지점번호)							AS NO_SOCIETY
	,		MAX(AP.DT_APPOINTED)							AS DT_APPOINTED
	,		CASE ISNULL(MAX(HD.특별위촉여부), 'F')
			WHEN 'T' THEN 1 ELSE 0 END						AS YN_SPECIAL
	,		CASE ISNULL(MAX(HD.모경동여부), 'F')
			WHEN 'T' THEN 1 ELSE 0 END						AS YN_INFOUSEAGREE
	,		CASE ISNULL(MAX(HD.생보유자격여부), 'F')
			WHEN 'T' THEN 1 ELSE 0 END						AS YN_LIFECERTIFY
	,		CASE ISNULL(MAX(HD.손보유자격여부), 'F')
			WHEN 'T' THEN 1 ELSE 0 END						AS YN_FIRECERTIFY
	,		1												AS PERSON_CNT
	
	,		SUM(JC.C101)						AS ISR101_CNT
	,		MAX(JC.ISR101_CODE)					AS ISR101_CODE
	,		MAX(JC.ISR101_DATE)					AS ISR101_DATE
	,		SUM(JC.C102)						AS ISR102_CNT
	,		MAX(JC.ISR102_CODE)					AS ISR102_CODE
	,		MAX(JC.ISR102_DATE)					AS ISR102_DATE
	,		SUM(JC.C103)						AS ISR103_CNT
	,		MAX(JC.ISR103_CODE)					AS ISR103_CODE
	,		MAX(JC.ISR103_DATE)					AS ISR103_DATE
	,		SUM(JC.C104)						AS ISR104_CNT
	,		MAX(JC.ISR104_CODE)					AS ISR104_CODE
	,		MAX(JC.ISR104_DATE)					AS ISR104_DATE
	,		SUM(JC.C105)						AS ISR105_CNT
	,		MAX(JC.ISR105_CODE)					AS ISR105_CODE
	,		MAX(JC.ISR105_DATE)					AS ISR105_DATE
	,		SUM(JC.C106)						AS ISR106_CNT
	,		MAX(JC.ISR106_CODE)					AS ISR106_CODE
	,		MAX(JC.ISR106_DATE)					AS ISR106_DATE
	,		SUM(JC.C107)						AS ISR107_CNT
	,		MAX(JC.ISR107_CODE)					AS ISR107_CODE
	,		MAX(JC.ISR107_DATE)					AS ISR107_DATE
	,		SUM(JC.C108)						AS ISR108_CNT
	,		MAX(JC.ISR108_CODE)					AS ISR108_CODE
	,		MAX(JC.ISR108_DATE)					AS ISR108_DATE
	,		SUM(JC.C109)						AS ISR109_CNT
	,		MAX(JC.ISR109_CODE)					AS ISR109_CODE
	,		MAX(JC.ISR109_DATE)					AS ISR109_DATE
	,		SUM(JC.C110)						AS ISR110_CNT
	,		MAX(JC.ISR110_CODE)					AS ISR110_CODE
	,		MAX(JC.ISR110_DATE)					AS ISR110_DATE
	,		SUM(JC.C111)						AS ISR111_CNT
	,		MAX(JC.ISR111_CODE)					AS ISR111_CODE
	,		MAX(JC.ISR111_DATE)					AS ISR111_DATE
	,		SUM(JC.C112)						AS ISR112_CNT
	,		MAX(JC.ISR112_CODE)					AS ISR112_CODE
	,		MAX(JC.ISR112_DATE)					AS ISR112_DATE
	,		SUM(JC.C113)						AS ISR113_CNT
	,		MAX(JC.ISR113_CODE)					AS ISR113_CODE
	,		MAX(JC.ISR113_DATE)					AS ISR113_DATE
	,		SUM(JC.C114)						AS ISR114_CNT
	,		MAX(JC.ISR114_CODE)					AS ISR114_CODE
	,		MAX(JC.ISR114_DATE)					AS ISR114_DATE
	,		SUM(JC.C115)						AS ISR115_CNT
	,		MAX(JC.ISR115_CODE)					AS ISR115_CODE
	,		MAX(JC.ISR115_DATE)					AS ISR115_DATE
	,		SUM(JC.C116)						AS ISR116_CNT
	,		MAX(JC.ISR116_CODE)					AS ISR116_CODE
	,		MAX(JC.ISR116_DATE)					AS ISR116_DATE
	,		SUM(JC.C117)						AS ISR117_CNT
	,		MAX(JC.ISR117_CODE)					AS ISR117_CODE
	,		MAX(JC.ISR117_DATE)					AS ISR117_DATE
	,		SUM(JC.C118)						AS ISR118_CNT
	,		MAX(JC.ISR118_CODE)					AS ISR118_CODE
	,		MAX(JC.ISR118_DATE)					AS ISR118_DATE
	,		SUM(JC.C119)						AS ISR119_CNT
	,		MAX(JC.ISR119_CODE)					AS ISR119_CODE
	,		MAX(JC.ISR119_DATE)					AS ISR119_DATE

	,		SUM(JC.C120)						AS ISR120_CNT
	,		MAX(JC.ISR120_CODE)					AS ISR120_CODE
	,		MAX(JC.ISR120_DATE)					AS ISR120_DATE
	
	,		SUM(JC.C201)						AS ISR201_CNT
	,		MAX(JC.ISR201_CODE)					AS ISR201_CODE
	,		MAX(JC.ISR201_DATE)					AS ISR201_DATE
	,		SUM(JC.C202)						AS ISR202_CNT
	,		MAX(JC.ISR202_CODE)					AS ISR202_CODE
	,		MAX(JC.ISR202_DATE)					AS ISR202_DATE
	,		SUM(JC.C203)						AS ISR203_CNT
	,		MAX(JC.ISR203_CODE)					AS ISR203_CODE
	,		MAX(JC.ISR203_DATE)					AS ISR203_DATE
	,		SUM(JC.C204)						AS ISR204_CNT
	,		MAX(JC.ISR204_CODE)					AS ISR204_CODE
	,		MAX(JC.ISR204_DATE)					AS ISR204_DATE
	,		SUM(JC.C205)						AS ISR205_CNT
	,		MAX(JC.ISR205_CODE)					AS ISR205_CODE
	,		MAX(JC.ISR205_DATE)					AS ISR205_DATE
	,		SUM(JC.C206)						AS ISR206_CNT
	,		MAX(JC.ISR206_CODE)					AS ISR206_CODE
	,		MAX(JC.ISR206_DATE)					AS ISR206_DATE
	,		SUM(JC.C207)						AS ISR207_CNT
	,		MAX(JC.ISR207_CODE)					AS ISR207_CODE
	,		MAX(JC.ISR207_DATE)					AS ISR207_DATE
	,		SUM(JC.C208)						AS ISR208_CNT
	,		MAX(JC.ISR208_CODE)					AS ISR208_CODE
	,		MAX(JC.ISR208_DATE)					AS ISR208_DATE
	,		SUM(JC.C209)						AS ISR209_CNT
	,		MAX(JC.ISR209_CODE)					AS ISR209_CODE
	,		MAX(JC.ISR209_DATE)					AS ISR209_DATE
	,		SUM(JC.C210)						AS ISR210_CNT
	,		MAX(JC.ISR210_CODE)					AS ISR210_CODE
	,		MAX(JC.ISR210_DATE)					AS ISR210_DATE
	,		SUM(JC.C211)						AS ISR211_CNT
	,		MAX(JC.ISR211_CODE)					AS ISR211_CODE
	,		MAX(JC.ISR211_DATE)					AS ISR211_DATE
	FROM	(
			SELECT	A.사원코드

			,		SUM(CASE WHEN A.보험사코드 = 'ISR101' THEN 1 ELSE 0 END)				AS C101
			,		MAX(CASE WHEN A.보험사코드 = 'ISR101' THEN A.사용인코드 ELSE '' END)	AS ISR101_CODE
			,		MAX(CASE WHEN A.보험사코드 = 'ISR101' THEN A.위촉일자 ELSE '' END)	AS ISR101_DATE
			,		SUM(CASE WHEN A.보험사코드 = 'ISR102' THEN 1 ELSE 0 END)				AS C102
			,		MAX(CASE WHEN A.보험사코드 = 'ISR102' THEN A.사용인코드 ELSE '' END)	AS ISR102_CODE
			,		MAX(CASE WHEN A.보험사코드 = 'ISR102' THEN A.위촉일자 ELSE '' END)	AS ISR102_DATE
			,		SUM(CASE WHEN A.보험사코드 = 'ISR103' THEN 1 ELSE 0 END)				AS C103
			,		MAX(CASE WHEN A.보험사코드 = 'ISR103' THEN A.사용인코드 ELSE '' END)	AS ISR103_CODE
			,		MAX(CASE WHEN A.보험사코드 = 'ISR103' THEN A.위촉일자 ELSE '' END)	AS ISR103_DATE
			,		SUM(CASE WHEN A.보험사코드 = 'ISR104' THEN 1 ELSE 0 END)				AS C104
			,		MAX(CASE WHEN A.보험사코드 = 'ISR104' THEN A.사용인코드 ELSE '' END)	AS ISR104_CODE
			,		MAX(CASE WHEN A.보험사코드 = 'ISR104' THEN A.위촉일자 ELSE '' END)	AS ISR104_DATE
			,		SUM(CASE WHEN A.보험사코드 = 'ISR105' THEN 1 ELSE 0 END)				AS C105
			,		MAX(CASE WHEN A.보험사코드 = 'ISR105' THEN A.사용인코드 ELSE '' END)	AS ISR105_CODE
			,		MAX(CASE WHEN A.보험사코드 = 'ISR105' THEN A.위촉일자 ELSE '' END)	AS ISR105_DATE
			,		SUM(CASE WHEN A.보험사코드 = 'ISR106' THEN 1 ELSE 0 END)				AS C106
			,		MAX(CASE WHEN A.보험사코드 = 'ISR106' THEN A.사용인코드 ELSE '' END)	AS ISR106_CODE
			,		MAX(CASE WHEN A.보험사코드 = 'ISR106' THEN A.위촉일자 ELSE '' END)	AS ISR106_DATE
			,		SUM(CASE WHEN A.보험사코드 = 'ISR107' THEN 1 ELSE 0 END)				AS C107
			,		MAX(CASE WHEN A.보험사코드 = 'ISR107' THEN A.사용인코드 ELSE '' END)	AS ISR107_CODE
			,		MAX(CASE WHEN A.보험사코드 = 'ISR107' THEN A.위촉일자 ELSE '' END)	AS ISR107_DATE
			,		SUM(CASE WHEN A.보험사코드 = 'ISR108' THEN 1 ELSE 0 END)				AS C108
			,		MAX(CASE WHEN A.보험사코드 = 'ISR108' THEN A.사용인코드 ELSE '' END)	AS ISR108_CODE
			,		MAX(CASE WHEN A.보험사코드 = 'ISR108' THEN A.위촉일자 ELSE '' END)	AS ISR108_DATE
			,		SUM(CASE WHEN A.보험사코드 = 'ISR109' THEN 1 ELSE 0 END)				AS C109
			,		MAX(CASE WHEN A.보험사코드 = 'ISR109' THEN A.사용인코드 ELSE '' END)	AS ISR109_CODE
			,		MAX(CASE WHEN A.보험사코드 = 'ISR109' THEN A.위촉일자 ELSE '' END)	AS ISR109_DATE
			,		SUM(CASE WHEN A.보험사코드 = 'ISR110' THEN 1 ELSE 0 END)				AS C110
			,		MAX(CASE WHEN A.보험사코드 = 'ISR110' THEN A.사용인코드 ELSE '' END)	AS ISR110_CODE
			,		MAX(CASE WHEN A.보험사코드 = 'ISR110' THEN A.위촉일자 ELSE '' END)	AS ISR110_DATE
			,		SUM(CASE WHEN A.보험사코드 = 'ISR111' THEN 1 ELSE 0 END)				AS C111
			,		MAX(CASE WHEN A.보험사코드 = 'ISR111' THEN A.사용인코드 ELSE '' END)	AS ISR111_CODE
			,		MAX(CASE WHEN A.보험사코드 = 'ISR111' THEN A.위촉일자 ELSE '' END)	AS ISR111_DATE
			,		SUM(CASE WHEN A.보험사코드 = 'ISR112' THEN 1 ELSE 0 END)				AS C112
			,		MAX(CASE WHEN A.보험사코드 = 'ISR112' THEN A.사용인코드 ELSE '' END)	AS ISR112_CODE
			,		MAX(CASE WHEN A.보험사코드 = 'ISR112' THEN A.위촉일자 ELSE '' END)	AS ISR112_DATE
			,		SUM(CASE WHEN A.보험사코드 = 'ISR113' THEN 1 ELSE 0 END)				AS C113
			,		MAX(CASE WHEN A.보험사코드 = 'ISR113' THEN A.사용인코드 ELSE '' END)	AS ISR113_CODE
			,		MAX(CASE WHEN A.보험사코드 = 'ISR113' THEN A.위촉일자 ELSE '' END)	AS ISR113_DATE
			,		SUM(CASE WHEN A.보험사코드 = 'ISR114' THEN 1 ELSE 0 END)				AS C114
			,		MAX(CASE WHEN A.보험사코드 = 'ISR114' THEN A.사용인코드 ELSE '' END)	AS ISR114_CODE
			,		MAX(CASE WHEN A.보험사코드 = 'ISR114' THEN A.위촉일자 ELSE '' END)	AS ISR114_DATE
			,		SUM(CASE WHEN A.보험사코드 = 'ISR115' THEN 1 ELSE 0 END)				AS C115
			,		MAX(CASE WHEN A.보험사코드 = 'ISR115' THEN A.사용인코드 ELSE '' END)	AS ISR115_CODE
			,		MAX(CASE WHEN A.보험사코드 = 'ISR115' THEN A.위촉일자 ELSE '' END)	AS ISR115_DATE
			,		SUM(CASE WHEN A.보험사코드 = 'ISR116' THEN 1 ELSE 0 END)				AS C116
			,		MAX(CASE WHEN A.보험사코드 = 'ISR116' THEN A.사용인코드 ELSE '' END)	AS ISR116_CODE
			,		MAX(CASE WHEN A.보험사코드 = 'ISR116' THEN A.위촉일자 ELSE '' END)	AS ISR116_DATE
			,		SUM(CASE WHEN A.보험사코드 = 'ISR117' THEN 1 ELSE 0 END)				AS C117
			,		MAX(CASE WHEN A.보험사코드 = 'ISR117' THEN A.사용인코드 ELSE '' END)	AS ISR117_CODE
			,		MAX(CASE WHEN A.보험사코드 = 'ISR117' THEN A.위촉일자 ELSE '' END)	AS ISR117_DATE
			,		SUM(CASE WHEN A.보험사코드 = 'ISR118' THEN 1 ELSE 0 END)				AS C118
			,		MAX(CASE WHEN A.보험사코드 = 'ISR118' THEN A.사용인코드 ELSE '' END)	AS ISR118_CODE
			,		MAX(CASE WHEN A.보험사코드 = 'ISR118' THEN A.위촉일자 ELSE '' END)	AS ISR118_DATE
			,		SUM(CASE WHEN A.보험사코드 = 'ISR119' THEN 1 ELSE 0 END)				AS C119
			,		MAX(CASE WHEN A.보험사코드 = 'ISR119' THEN A.사용인코드 ELSE '' END)	AS ISR119_CODE
			,		MAX(CASE WHEN A.보험사코드 = 'ISR119' THEN A.위촉일자 ELSE '' END)	AS ISR119_DATE

			,		SUM(CASE WHEN A.보험사코드 = 'ISR119' THEN 1 ELSE 0 END)				AS C120
			,		MAX(CASE WHEN A.보험사코드 = 'ISR120' THEN A.사용인코드 ELSE '' END)	AS ISR120_CODE
			,		MAX(CASE WHEN A.보험사코드 = 'ISR120' THEN A.위촉일자 ELSE '' END)	AS ISR120_DATE

			,		SUM(CASE WHEN A.보험사코드 = 'ISR201' THEN 1 ELSE 0 END)				AS C201
			,		MAX(CASE WHEN A.보험사코드 = 'ISR201' THEN A.사용인코드 ELSE '' END)	AS ISR201_CODE
			,		MAX(CASE WHEN A.보험사코드 = 'ISR201' THEN A.위촉일자 ELSE '' END)	AS ISR201_DATE
			,		SUM(CASE WHEN A.보험사코드 = 'ISR202' THEN 1 ELSE 0 END)				AS C202
			,		MAX(CASE WHEN A.보험사코드 = 'ISR202' THEN A.사용인코드 ELSE '' END)	AS ISR202_CODE
			,		MAX(CASE WHEN A.보험사코드 = 'ISR202' THEN A.위촉일자 ELSE '' END)	AS ISR202_DATE
			,		SUM(CASE WHEN A.보험사코드 = 'ISR203' THEN 1 ELSE 0 END)				AS C203
			,		MAX(CASE WHEN A.보험사코드 = 'ISR203' THEN A.사용인코드 ELSE '' END)	AS ISR203_CODE
			,		MAX(CASE WHEN A.보험사코드 = 'ISR203' THEN A.위촉일자 ELSE '' END)	AS ISR203_DATE
			,		SUM(CASE WHEN A.보험사코드 = 'ISR204' THEN 1 ELSE 0 END)				AS C204
			,		MAX(CASE WHEN A.보험사코드 = 'ISR204' THEN A.사용인코드 ELSE '' END)	AS ISR204_CODE
			,		MAX(CASE WHEN A.보험사코드 = 'ISR204' THEN A.위촉일자 ELSE '' END)	AS ISR204_DATE
			,		SUM(CASE WHEN A.보험사코드 = 'ISR205' THEN 1 ELSE 0 END)				AS C205
			,		MAX(CASE WHEN A.보험사코드 = 'ISR205' THEN A.사용인코드 ELSE '' END)	AS ISR205_CODE
			,		MAX(CASE WHEN A.보험사코드 = 'ISR205' THEN A.위촉일자 ELSE '' END)	AS ISR205_DATE
			,		SUM(CASE WHEN A.보험사코드 = 'ISR206' THEN 1 ELSE 0 END)				AS C206
			,		MAX(CASE WHEN A.보험사코드 = 'ISR206' THEN A.사용인코드 ELSE '' END)	AS ISR206_CODE
			,		MAX(CASE WHEN A.보험사코드 = 'ISR206' THEN A.위촉일자 ELSE '' END)	AS ISR206_DATE
			,		SUM(CASE WHEN A.보험사코드 = 'ISR207' THEN 1 ELSE 0 END)				AS C207
			,		MAX(CASE WHEN A.보험사코드 = 'ISR207' THEN A.사용인코드 ELSE '' END)	AS ISR207_CODE
			,		MAX(CASE WHEN A.보험사코드 = 'ISR207' THEN A.위촉일자 ELSE '' END)	AS ISR207_DATE
			,		SUM(CASE WHEN A.보험사코드 = 'ISR208' THEN 1 ELSE 0 END)				AS C208
			,		MAX(CASE WHEN A.보험사코드 = 'ISR208' THEN A.사용인코드 ELSE '' END)	AS ISR208_CODE
			,		MAX(CASE WHEN A.보험사코드 = 'ISR208' THEN A.위촉일자 ELSE '' END)	AS ISR208_DATE
			,		SUM(CASE WHEN A.보험사코드 = 'ISR209' THEN 1 ELSE 0 END)				AS C209
			,		MAX(CASE WHEN A.보험사코드 = 'ISR209' THEN A.사용인코드 ELSE '' END)	AS ISR209_CODE
			,		MAX(CASE WHEN A.보험사코드 = 'ISR209' THEN A.위촉일자 ELSE '' END)	AS ISR209_DATE
			,		SUM(CASE WHEN A.보험사코드 = 'ISR210' THEN 1 ELSE 0 END)				AS C210
			,		MAX(CASE WHEN A.보험사코드 = 'ISR210' THEN A.사용인코드 ELSE '' END)	AS ISR210_CODE
			,		MAX(CASE WHEN A.보험사코드 = 'ISR210' THEN A.위촉일자 ELSE '' END)	AS ISR210_DATE
			,		SUM(CASE WHEN A.보험사코드 = 'ISR211' THEN 1 ELSE 0 END)				AS C211
			,		MAX(CASE WHEN A.보험사코드 = 'ISR211' THEN A.사용인코드 ELSE '' END)	AS ISR211_CODE
			,		MAX(CASE WHEN A.보험사코드 = 'ISR211' THEN A.위촉일자 ELSE '' END)	AS ISR211_DATE
			
			FROM	사원_사용인코드					A	--WITH(NOLOCK INDEX=idx_사원_사용인코드_1)
					LEFT OUTER JOIN 사원마스터		B	ON	A.사원코드 = B.사원코드
			WHERE	A.정산점포코드 = '0000000010'					--KGA에셋 코드만, AAKG
			AND		A.위촉일자 <= @CUR_MON_E 					--위촉일, '20151031'
			AND		ISNULL(A.대표코드여부, 'F') = 'F'				--대표코드제외
			AND		ISNULL(B.회사코드, '') <> ''					--무소속제외
			AND		CASE WHEN ISNULL(A.해촉일자, '') = '' THEN '99991231' ELSE A.해촉일자 END >	@CUR_MON_E		--말소일이 조회년월 보다 큰거 재적으로 봄, '20151031'	
			AND		CASE WHEN ISNULL(B.퇴직여부, 'F') = 'F'	THEN '99991231' ELSE B.퇴직일자 END >	@CUR_MON_E	--퇴지자제외, '20151031'
			GROUP BY A.사원코드
			)					JC
			LEFT OUTER JOIN 사원마스터_시점별V  HU  ON  JC.사원코드 = HU.사원코드 AND @CUR_MON_E BETWEEN HU.시작년월 AND HU.종료년월 
			LEFT OUTER JOIN 사원_상세1		HD	ON	HU.사원코드 = HD.사원코드
			LEFT OUTER JOIN 점포마스터		BR	ON	HU.점포코드 = BR.점포코드
			LEFT OUTER JOIN (--위촉정보
							SELECT	사원코드
							,	MAX(접수일자)	AS DT_APPOINTED
							FROM	사원_위촉계약서접수이력
							GROUP BY 사원코드
							HAVING ISNULL(MAX(접수일자), '') <> ''
							)		AP	ON	HU.사원코드 = AP.사원코드
	WHERE	1=1
	AND		(
			JC.C101 + JC.C102 + JC.C103 + JC.C104 + JC.C105 
			+ JC.C106 + JC.C107 + JC.C108 + JC.C109 + JC.C110 
			+ JC.C111 + JC.C112 + JC.C113 + JC.C114 + JC.C115 
			+ JC.C116 + JC.C117 + JC.C118 + JC.C119 + JC.C120
			+	JC.C201 + JC.C202 + JC.C203 + JC.C204 + JC.C205 
			+ JC.C206 + JC.C207 + JC.C208 + JC.C209 + JC.C210 
			+ JC.C211
			)
		 >	0
	AND		HU.사원코드 IS NOT NULL
	AND		BR.점포코드 IS NOT NULL
	GROUP BY JC.사원코드
	, HU.점포코드
	, HU.팀
            )   A
    ;

