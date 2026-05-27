
 -- 신전산 MegaNet 반영 완료

-- =============================================
-- Author:	김종진
-- Create date: 2016.04.05
-- Description:	

-- exec P_지급_증번별수입수수료 '20170630','0000767'
-- =============================================
CREATE PROCEDURE [dbo].[P_지급_증번별수입수수료]
(
	@마감일자	varchar(8)
	,@본부코드	varchar(10)
)
AS
BEGIN
	SET NOCOUNT ON;

	declare 
		@n마감일자 varchar(8) = '';

  --******************** 임시테이블 (시작) ************************************
  CREATE TABLE #수수료(
   수령사원코드  VARCHAR(50),
   본부명        VARCHAR(100),
   지사명        VARCHAR(100),
   지점명        VARCHAR(100),
   팀명          VARCHAR(100),
   증권번호      VARCHAR(50),
   상품구분      VARCHAR(50),
   상품명        VARCHAR(200),
   계약일자      VARCHAR(10),
   제휴사        VARCHAR(50),
   계약자명      VARCHAR(50),
   납입방법      VARCHAR(50),
   납입회차      INT DEFAULT 0,
   최종납입일    VARCHAR(10),
   구분          VARCHAR(50),
   상세구분      VARCHAR(50),
   상태          VARCHAR(50),
   차량번호      VARCHAR(50),
   보험료        NUMERIC(18,0) DEFAULT 0,
   환산보험료    NUMERIC(18,0) DEFAULT 0,
   회사환산      NUMERIC(18,0) DEFAULT 0,
   초회수수료    NUMERIC(18,0) DEFAULT 0,
   유지수수료    NUMERIC(18,0) DEFAULT 0,
   환수수수료    NUMERIC(18,0) DEFAULT 0,
   기타수수료    NUMERIC(18,0) DEFAULT 0,
   수수료총액    NUMERIC(18,0) DEFAULT 0,
   자동차비례    NUMERIC(18,0) DEFAULT 0,
   자동차성과    NUMERIC(18,0) DEFAULT 0,
   제휴사구분    VARCHAR(50)
  )
  --******************** 임시테이블 (끝) ************************************

	select @n마감일자 = convert(varchar(8), dateadd(dd,-1,dateadd(mm,1,left(@마감일자,6)+'01')),112);

	if exists(select 'X' from 지급_사업단계약업로드 (NOLOCK) where 본부코드 = @본부코드 and 업적년월 = LEFT(@n마감일자,6))
	begin
	    --파라미터 : 마감일자, 검색구분,본부코드,보험사코드
		exec P_수수료사업단계약엑셀업로드_조회 @마감일자, '전체', @본부코드, 'ISR107';  --ISR107	한화생명

		return;
	end;

	--0000000767	메가솔로몬  : 데이터 없으면 아래 로직 사용하지 않음.(자료가 없으면... 수입자료 보여주지 않음)
	--2017.07.24 백지수 과장 협의 완료
	IF @본부코드 = '0000000767' 
	BEGIN
	    SELECT	@n마감일자 AS 마감일자, 수령사원코드 AS 사원코드, '' AS 사원명, 제휴사 AS 보험사코드,'' AS 보험사명,증권번호,상품명,상품구분,차량번호,계약일자,최종납입일
				,상태 AS 납입구분,납입방법,납입회차,보험료,환산보험료,초회수수료,유지수수료,환수수수료,자동차비례,자동차성과
		  FROM	#수수료 
       
	     RETURN;
    END

    INSERT #수수료(수령사원코드,본부명,지사명,지점명,팀명,증권번호,상품구분,상품명,계약일자,제휴사,계약자명,납입방법,납입회차,최종납입일,구분,상세구분,
	               상태,차량번호,보험료,환산보험료,회사환산,초회수수료,유지수수료,환수수수료,기타수수료,수수료총액,자동차비례,자동차성과,제휴사구분)
	select 수령사원코드,본부명,지사명,지점명,팀명,
	       증권번호,상품구분,상품명,계약일자,제휴사,계약자명,납입방법,납입회차,최종납입일,구분,상세구분,
	       상태,차량번호
		   ,max(isnull(보험료,0)) AS 보험료
		   ,max(isnull(환산보험료,0)) AS 환산보험료
		   ,0 AS 회사환산
		   ,sum(초회수수료) AS 초회수수료
		   ,sum(유지수수료) AS 유지수수료
		   ,sum(환수수수료) AS 환수수수료
		   ,sum(isnull(기타수수료,0)) AS 기타수수료
	       ,sum(isnull(초회수수료,0)+isnull(유지수수료,0)+ISNULL(환수수수료,0) + ISNULL(기타수수료,0)) AS 수수료총액
	       ,sum(isnull(자동차비례수수료,0)) AS 자동차비례
	       ,sum(isnull(자동차성과수수료,0)) AS 자동차성과
	       ,제휴사구분
	from	Pay_증권번호별수수료V  (NOLOCK)
	where	업적년월 = LEFT(@n마감일자,6)
	and		본부코드 = @본부코드
	group by 수령사원코드,본부명,지사명,지점명,팀명,증권번호,상품구분,상품명,계약일자,제휴사,계약자명,납입방법
			,납입회차,최종납입일,구분,상세구분,상태,차량번호,제휴사구분

	-- 결과 *********************************************************************************************************************
	if @본부코드 = '0000000002'
	begin		
		select	@n마감일자 as 마감일자,a.수령사원코드 as 사원코드, b.사원명
		        ,a.제휴사 as 보험사코드,LTRIM(RTRIM(c.NM_CODE)) AS 보험사명
				,a.증권번호,a.상품명,a.상품구분,a.차량번호,a.계약일자,a.최종납입일
				,a.상태 as 납입구분,a.납입방법,a.납입회차,a.보험료,a.환산보험료,a.초회수수료,a.유지수수료,a.환수수수료,a.자동차비례,a.자동차성과
		from	#수수료 as a
				inner join 사원마스터V as b (nolock) on a.수령사원코드 = b.사원코드
				inner join SY_HRCODE   as c (nolock) on a.제휴사 = c.CD_CODE AND c.CL_CODE = 'IS01' AND c.CD_CODE <> '*'
				inner join 사원수수료등급이력 as e (nolock) on a.수령사원코드 = e.사원코드
		where	LEFT(@n마감일자,6) BETWEEN LEFT(E.시작일자,6) AND LEFT(E.종료일자,6)

	end
	else if @본부코드 = '0000000014'
	begin
		select	@n마감일자 as 마감일자,a.수령사원코드 as 사원코드, b.사원명
		        ,a.제휴사 as 보험사코드,LTRIM(RTRIM(c.NM_CODE)) AS 보험사명
				,a.증권번호,a.상품명,a.상품구분,a.차량번호,a.계약일자,a.최종납입일
				,a.상태 as 납입구분,a.납입방법,a.납입회차,a.보험료,a.환산보험료,a.초회수수료,a.유지수수료,a.환수수수료,a.자동차비례,a.자동차성과
		from	#수수료 as a
				inner join 사원마스터V as b (nolock) on a.수령사원코드 = b.사원코드
				inner join SY_HRCODE   as c (nolock) on a.제휴사 = c.CD_CODE AND c.CL_CODE = 'IS01' AND c.CD_CODE <> '*'
		where	b.본부 = '0000000019'   --b.지사코드 = '0000000019'
	end
	else 
	begin

		select	@n마감일자 as 마감일자,a.수령사원코드 as 사원코드, b.사원명,a.제휴사 as 보험사코드,c.NM_CODE 보험사명,a.증권번호,a.상품명,a.상품구분,a.차량번호,a.계약일자,a.최종납입일
				,a.상태 as 납입구분,a.납입방법,a.납입회차,a.보험료,a.환산보험료,a.초회수수료,a.유지수수료,a.환수수수료,a.자동차비례,a.자동차성과
		from	#수수료 as a
				inner join 사원마스터V as b (nolock) on a.수령사원코드 = b.사원코드
				inner join SY_HRCODE   as c (nolock) on a.제휴사 = c.CD_CODE AND c.CL_CODE = 'IS01' AND c.CD_CODE <> '*'

	end -- end of if~else

END
