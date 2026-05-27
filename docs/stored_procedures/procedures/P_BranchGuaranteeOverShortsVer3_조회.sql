
CREATE PROC [dbo].[P_BranchGuaranteeOverShortsVer3_조회]
/*========================================================*/
-- 작성일   :   2016.06.20
-- 작성자   :   
-- 설명     :   지점입보현황 Ver3 - 조회
-- 변경이력 :   2015.12.08  생성 후 미등록건 처리할수 있게 수정 - 박수현요청
--              2015.12.14
--              최고수수료년월, 최고수수료금액 추가
--
--              20160105 전산개발요청 2411 |          | 박종규
--                  자료생성결과와 무관하게 입보율을 단순히 화면상의 (입보액 / 확정액)로 보여지게
--
--              20160107 전산개발요청 2411 | 추가요청 | 박종규
--                  자료생성결과와 무관하게 과부족을 단순히 화면상의 (확정액 - 입보액)로 보여지게
--
--              20160108 전산개발요청 2411 | 추가요청 | 박종규
--                  자료생성결과와 무관하게 과부족을 단순히 화면상의 (입보액 - 확정액)로 보여지게
--
--              20160303 전산개발요청 2441 | 추가요청 | 박종규
--                  지점장 컬럼옆에 사원번호 컬럼추가
--
--              20160304 전산개발요청 2442 | 추가요청 | 박수현
--                  중복값 존재로 개발된거 삭제
--
--              2016.03.10 전산개발요청 2444 | 추가요청 | 박종규
--                  개선 : 지사(본점)만 조회, 지점만 각각 조회 되게
--
--              2016.05.10 전산개발요청 2488 | 박종규 - 분급잔액 추가
--                  2016.05.17 이사회 미통과로 삭제
--
-- EXEC [dbo].[P_BranchGuaranteeOverShortsVer3_조회] '201612','0000000001',''
--
/*========================================================*/
 @업적년월          AS  NVARCHAR(6)
, @점포코드				AS	NVARCHAR(10)
 
--    @CD_REGION      AS  NVARCHAR(10)    --지역
--,   @CD_DIVISION    AS  NVARCHAR(10)    --지사
--,   @CD_BRANCH      AS  NVARCHAR(10)    --지점

,@직할여부             AS  NVARCHAR(1)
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
		*/

    --마감 여부 체크(조회할 수 없는 날짜)
    IF EXISTS   (
                SELECT  1
                FROM    SY_HRCODE
                WHERE   CL_CODE = 'IS104'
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

	SET @업적년월_이관용 = CASE WHEN @업적년월_이관용 > '201702' THEN @업적년월 ELSE @업적년월_이관용 END

    SELECT  GR.업적년월

    ,       BB.본부
    ,       BB.지사
    ,       BB.지점

    ,       GR.본점여부
    ,       GR.점포구분
	,		BR.협회등록지점장코드
    ,       GR.점포장
    ,       CASE WHEN ISNULL(GR.지사장확약서, '') = ''
            THEN 'F'
            ELSE GR.지사장확약서  -- BR.입보확약서
            END                 AS 지사장확약서
    ,       GR.설립승인일
	,		CASE WHEN ISNULL(BR.폐쇄일자,'') = '99991231' THEN '' ELSE  ISNULL(BR.폐쇄일자,'') END AS 폐쇄일자
    ,       GR.영업월

    ,       BR.휴대폰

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
    ,       GR.전월수수료 + GR.전전월수수료 + GR.전전전월수수료  AS 입보금합계
    ,       GR.전월수수료
    ,       GR.전전월수수료
    ,       GR.전전전월수수료
    ,       GR.직3평균수수료
    ,       GR.당월예상수수료

    ,       GR.최고수수료년월
    ,       GR.최고수수료금액
    --2015.12.30
    ,       GR.근저당권
        +   GR.질권설정
        +   GR.현금예치      AS 직담보액
    ,       CASE WHEN GR.입보총액 = 0
            THEN 0
            ELSE (GR.근저당권 + GR.질권설정 + GR.현금예치) / GR.입보총액 * 100
            END                 AS 직담보_입보액대비
    --
    ,       GR.근저당권
    ,       GR.근저당과부족
    ,       GR.질권설정
    ,       GR.현금예치
    ,       GR.회사주식

    ,       GR.위험충당금
    ,       GR.위험충당금환급
    ,       GR.위험충당금잔액
    ,       GR.직3평균수수료20p

    ,       GR.협회등록지점담보합계
    ,       GR.협회미등록지점담보합계

    -- 20160303 전산개발요청 2441 | 추가요청 | 박종규
    -- 지점장 컬럼옆에 사원번호 컬럼추가
    -- 20160304 전산개발요청 2442 | 추가요청 | 박수현
    -- 중복값 존재로 개발된거 삭제
    --,       HP.NO_EMP

    ,       BB.직할여부
	-- sp_tablespec BR_GUARANTEE_SHORTS_BRANCH_VER3
    --2016.05.10 전산개발요청 2488 | 박종규 - 분급잔액 추가
    --2016.05.17 이사회 미통과로 삭제
    ,       ISNULL(GR.미지급총액,0)		as 분급잔액
	-- 20170201 s
	,       'Gulim,9,Bold' 폰트
	,		'black' 색상
	,		'0' 체크
    FROM    BR_GUARANTEE_SHORTS_BRANCH_VER3                 GR
            LEFT OUTER JOIN 점포마스터                         BR  ON  GR.점포코드 = BR.점포코드
			INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드, @업적년월_이관용) BB ON GR.점포코드 = BB.점포코드

   
    WHERE   GR.업적년월 = @업적년월
	 and    GR.점포코드 not in ('0000000001')
	AND		(len(@직할여부)=0 OR BR.직할여부 = @직할여부)

    ORDER BY BR.순서3
    ;
END



