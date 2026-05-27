





CREATE PROC [dbo].[P_DivisionGuaranteeOverShortsVer3_조회]
/*========================================================*/
-- 작성일   :   2016.06.22
-- 작성자   :   
-- 설명     :   지사입보현황 Ver3 - 조회
-- 변경이력 :   2015.12.08  생성 후 미등록건 처리할수 있게 수정 - 박수현요청
--
--              20160105 전산개발요청 2411 |          | 박종규
--              자료생성결과와 무관하게 입보율을 단순히 화면상의 (입보액 / 확정액)로 보여지게
--
--              20160107 전산개발요청 2411 | 추가요청 | 박종규
--              자료생성결과와 무관하게 과부족을 단순히 화면상의 (확정액 - 입보액)로 보여지게
--
--              20160108 전산개발요청 2411 | 추가요청 | 박종규
--              자료생성결과와 무관하게 과부족을 단순히 화면상의 (입보액 - 확정액)로 보여지게
--
-- EXEC [dbo].[P_DivisionGuaranteeOverShortsVer3_조회] '201702','0000000001'
/*========================================================*/
 @업적년월			AS  NVARCHAR(6)
, @점포코드				AS	NVARCHAR(10)
 
--    @CD_REGION      AS  NVARCHAR(10)    --지역
--,   @CD_DIVISION    AS  NVARCHAR(10)    --지사
AS

DECLARE @MESSAGE    AS  NVARCHAR(200)
,		@업적년월_이관용	AS NVARCHAR(6)
;

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

SET ANSI_WARNINGS OFF
SET ARITHIGNORE ON
SET ARITHABORT OFF

/*
		DECLARE @본부코드 NVARCHAR(10)	=	''
		DECLARE @지사코드 NVARCHAR(10)	=	''
		DECLARE @점포레벨 NVARCHAR(1)	=	''


		SELECT @점포레벨 = 점포레벨 FROM 점포마스터 WHERE 점포코드 = @점포코드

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
			*/

    --마감 여부 체크(조회할 수 없는 날짜)
    IF EXISTS   (
                SELECT  1
                FROM    SY_HRCODE
                WHERE   1=1
                AND     CL_CODE = 'IS104'
                AND     CD_CODE = @업적년월
                )
        BEGIN
            SET @MESSAGE = '조회하실 수 없는 날짜입니다.';
            RAISERROR(@MESSAGE, 16, -1);
            RETURN;
        END

    --앞으로 가면 안됨
    SET @업적년월 = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -1, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6);

	SET @업적년월_이관용 = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, 1, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6);

	SET @업적년월_이관용 = CASE WHEN @업적년월_이관용 > '201703' THEN @업적년월 ELSE @업적년월_이관용 END

	SET @점포코드 = CASE WHEN @점포코드 = '' THEN '0000000001' ELSE @점포코드 END

    SELECT  GR.업적년월

    ,       BB.본부				AS 본부		--RG.점포코드	
    ,       BB.지사				AS 지사		--DV.점포코드
    ,       BB.지사명			AS 지사명		--DV.점포명

    ,       GR.점포구분
    ,       GR.점포장
    ,       CASE WHEN ISNULL(GR.지사장확약서, '') = ''
            THEN 'F'
            ELSE GR.지사장확약서
            END                 AS 지사장확약서
    ,       GR.설립승인일
    ,       GR.영업월

    ,       GR.확정액3분의1
    ,       GR.산출액3분의1
    ,       GR.입보총액

--              20160105 전산개발요청 2411 |          | 박종규
--              자료생성결과와 무관하게 입보율을 단순히 화면상의 (입보액/확정액)로 보여지게
    --,       GR.IPBO_RATE * 100  AS IPBO_RATE
    ,       ( GR.입보총액 / GR.확정액3분의1 ) * 100       AS 입보율

--              20160107 전산개발요청 2411 | 추가요청 | 박종규
--              자료생성결과와 무관하게 과부족을 단순히 화면상의 (확정액 - 입보액)로 보여지게
    --,       GR.OVERSHORT_DIV3

--              20160108 전산개발요청 2411 | 추가요청 | 박종규
--              자료생성결과와 무관하게 과부족을 단순히 화면상의 (입보액 - 확정액)로 보여지게
    --,       ( GR.FINAL_DIV3 - GR.IPBO_AMT )             AS OVERSHORT_DIV3
    ,       ( GR.입보총액 - GR.확정액3분의1 )             AS 과부족3분의1

    --
    ,       GR.전월수수료 + GR.전전월수수료 + GR.전전전월수수료  AS 입보금합계		--PMON_SUM
    ,       GR.전월수수료
    ,       GR.전전월수수료
    ,       GR.전전전월수수료
    ,       GR.직3평균수수료
    ,       GR.당월예상수수료

    ,       GR.근저당권
    ,       GR.근저당과부족
    ,       GR.질권설정
    ,       GR.현금예치
    ,       GR.회사주식

    ,       GR.위험충당금
    ,       GR.위험충당금환급
    ,       GR.위험충당금잔액
    ,       GR.직3평균수수료20p

    ,       GR.예하지점산출액3분의1
    ,       GR.예하지점입보총액
    ,       GR.예하지점과부족3분의1
    ,       GR.예하지점근저당권
    ,       GR.예하지점근저당과부족
    ,       GR.예하지점질권설정
    ,       GR.예하지점현금예치
    ,       GR.예하지점직3평균수수료20p
	-- 20170201 s
	,       'Gulim,9,Bold' 폰트
	,		'black' 색상
	,		'0' 체크

    FROM                    BR_GUARANTEE_SHORTS_DIVISION_VER3   GR			-- select * from BR_GUARANTEE_SHORTS_DIVISION_VER3
            --LEFT OUTER JOIN 점포마스터                          DV  ON  GR.점포코드 = DV.점포코드
            --LEFT OUTER JOIN 점포마스터                          RG  ON  DV.직상점포코드 = RG.점포코드

			INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드, @업적년월_이관용) BB ON GR.점포코드 = BB.점포코드

    WHERE   1=1
    AND     GR.업적년월 = @업적년월

	--AND		(len(@본부코드)=0 OR RG.점포코드 = @본부코드)
	
	--AND		(len(@지사코드)=0 OR DV.점포코드 = @지사코드)

    ORDER BY BB.순서3		--DV.순서1
    ;

/*
    SELECT  COUNT(BR.CD_DIVISION)   AS  NOT_REGIST_COUNT
    FROM                    BR_GUARANTEE_SHORTS_BRANCH_VER3 BSR
            LEFT OUTER JOIN OG_DEPT                         BR  ON  BSR.CD_BRANCH = BR.CD_DEPT
    WHERE   1=1
    AND     BSR.업적년월     = @업적년월
    AND     BR.CD_DIVISION  NOT IN   (
                                     SELECT  CD_DIVISION
                                     FROM    BR_GUARANTEE_SHORTS_DIVISION_VER3
                                     WHERE   1=1
                                     AND     업적년월 = @업적년월
                                     )
*/

END





